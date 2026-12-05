import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { requireUser } from "@/lib/auth-middleware";
import { normalizarNome, numero, riscoDe } from "@/lib/escola";

const ESQUEMA_EXTRACAO = {
  type: "object",
  properties: {
    linhas: {
      type: "array",
      description:
        "O relatório do BI tem uma linha por aluno no formato 'NOME - CGM' (ex.: 'ESTUDANTE FICTÍCIO - 0000000000') e, para cada disciplina (cabeçalho como 'ARTE - 704'), quatro colunas: 1ºTri, 2ºTri, 3ºTri e Total. Retorne UMA entrada por aluno E por disciplina, separando nome e CGM, com t1, t2, t3 (ignore a coluna Total e as linhas de cabeçalho, filtros e 'Pontos avaliados por disciplina'). Em relatórios de frequência, uma entrada por aluno (e disciplina, se houver).",
      items: {
        type: "object",
        properties: {
          nome: { type: ["string", "null"], description: "Nome completo do estudante" },
          cgm: { type: ["string", "null"], description: "Código Geral de Matrícula" },
          turma: { type: ["string", "null"] },
          curso: { type: ["string", "null"] },
          disciplina: { type: ["string", "null"], description: "Componente curricular da linha" },
          t1: { type: ["number", "null"], description: "Nota do 1º trimestre" },
          t2: { type: ["number", "null"], description: "Nota do 2º trimestre" },
          t3: { type: ["number", "null"], description: "Nota do 3º trimestre" },
          aulas: { type: ["number", "null"], description: "Total de aulas" },
          faltas: { type: ["number", "null"], description: "Total de faltas" },
          percentual: { type: ["number", "null"], description: "Percentual de frequência de 0 a 100" },
        },
      },
    },
  },
  required: ["linhas"],
};

const LINHA_IGNORADA =
  /^(total|subtotal|totais|media|m[eé]dia|geral|legenda|relat[oó]rio|escola|estabelecimento|nome do aluno|aluno|estudante|disciplina|componente)\b/i;

function hashConteudo(texto) {
  let hash = 5381;
  for (let i = 0; i < texto.length; i += 1) hash = ((hash << 5) + hash + texto.charCodeAt(i)) | 0;
  return `${(hash >>> 0).toString(36)}-${texto.length}`;
}

async function listarTudo(entidade, filtros, limite = 500) {
  const todos = [];
  let cursor;
  for (let pagina = 0; pagina < 10; pagina += 1) {
    const res = await entidade.filter(filtros, {
      limit: limite,
      ...(cursor ? { cursor } : {}),
    });
    const itens = Array.isArray(res) ? res : res?.items || [];
    todos.push(...itens);
    if (Array.isArray(res) || !res?.has_more || !res?.next_cursor) break;
    cursor = res.next_cursor;
  }
  return todos;
}

function normalizarLinhas(brutas, tipo) {
  const avisos = [];
  const registros = [];
  const vistos = new Set();
  let ignoradas = 0;

  for (const bruta of Array.isArray(brutas) ? brutas : []) {
    let nome = String(bruta?.nome || "").replace(/\s+/g, " ").trim();
    let cgm = String(bruta?.cgm ?? "").replace(/[^\dA-Za-z]/g, "");
    const junto = nome.match(/^(.*?)\s*-\s*(\d{6,})$/);
    if (junto) {
      nome = junto[1].trim();
      if (!cgm) cgm = junto[2];
    }
    const disciplina = String(bruta?.disciplina || "").replace(/\s+/g, " ").trim();
    const turma = String(bruta?.turma || "").trim();
    const curso = String(bruta?.curso || "").trim();

    if (!nome && !cgm) {
      ignoradas += 1;
      continue;
    }
    if (!cgm && /^(total|subtotal|totais|m[eé]dia|geral|legenda|relat[oó]rio|escola|disciplina|componente)/i.test(nome)) {
      ignoradas += 1;
      avisos.push(`Linha de total/cabeçalho ignorada: "${nome.slice(0, 40)}"`);
      continue;
    }

    const base = {
      cgm: cgm || `N${normalizarNome(nome).replace(/[^A-Z]/g, "").slice(0, 40)}`,
      nome,
      turma,
      curso,
      disciplina,
    };

    if (tipo === "notas") {
      const trims = [
        ["1", numero(bruta?.t1)],
        ["2", numero(bruta?.t2)],
        ["3", numero(bruta?.t3)],
      ].filter(([, valor]) => valor !== null);

      if (!trims.length) {
        ignoradas += 1;
        continue;
      }
      for (const [trimestre, valor] of trims) {
        const chave = `${base.cgm}|${disciplina}|${trimestre}`;
        if (vistos.has(chave)) {
          avisos.push(`Nota repetida no arquivo: ${nome || cgm} · ${disciplina} ${trimestre}º`);
          continue;
        }
        vistos.add(chave);
        registros.push({ ...base, trimestre, valor });
      }
    } else {
      const aulas = numero(bruta?.aulas);
      const faltas = numero(bruta?.faltas);
      let percentual = numero(bruta?.percentual);
      if (percentual === null && aulas && faltas !== null) {
        percentual = Math.max(0, Math.min(100, ((aulas - faltas) / aulas) * 100));
      }
      if (percentual === null) {
        ignoradas += 1;
        avisos.push(`Frequência não identificada para ${nome || cgm}`);
        continue;
      }
      const chave = `${base.cgm}|${disciplina}`;
      if (vistos.has(chave)) {
        avisos.push(`Frequência repetida no arquivo: ${nome || cgm}`);
        continue;
      }
      vistos.add(chave);
      registros.push({ ...base, aulas, faltas, percentual });
    }
  }

  return { registros, avisos, ignoradas };
}

export const analisarArquivo = createServerFn({ method: "POST" })
  .middleware([requireUser])
  .validator(
    z.object({
      file_uri: z.string().min(1),
      arquivo: z.string().min(1).max(300),
      tipo: z.enum(["notas", "frequencia"]),
    })
  )
  .handler(async ({ data, context }) => {
    const db = context.getBase44().asServiceRole;
    const extracao = await db.integrations.Core.ExtractDataFromUploadedFile({
      file_url: data.file_uri,
      json_schema: ESQUEMA_EXTRACAO,
    });

    if (extracao?.status !== "success") {
      return {
        ok: false,
        erro: extracao?.details || "Não foi possível ler a tabela deste arquivo.",
        linhas: [],
        avisos: [],
      };
    }

    const saida = extracao.output;
    const brutas = Array.isArray(saida) ? saida : saida?.linhas || [];
    const { registros, avisos, ignoradas } = normalizarLinhas(brutas, data.tipo);

    if (!registros.length) {
      return {
        ok: false,
        erro: "Nenhuma linha válida encontrada. Confira se o relatório traz nome e CGM do estudante.",
        linhas: [],
        avisos,
      };
    }

    return {
      ok: true,
      linhas: registros,
      avisos: avisos.slice(0, 40),
      ignoradas,
      hash: hashConteudo(`${data.arquivo}|${data.tipo}|${JSON.stringify(registros)}`),
    };
  });

export const consolidarImportacao = createServerFn({ method: "POST" })
  .middleware([requireUser])
  .validator(
    z.object({
      arquivo: z.string().min(1).max(300),
      tipo: z.enum(["notas", "frequencia"]),
      etapa: z.string().max(60).optional(),
      curso: z.string().max(120).optional(),
      turma: z.string().max(120).optional(),
      hash: z.string().max(80).optional(),
      linhas: z
        .array(
          z.object({
            cgm: z.string().min(1).max(160),
            nome: z.string().max(200).optional(),
            turma: z.string().max(120).optional(),
            curso: z.string().max(120).optional(),
            disciplina: z.string().max(120).optional(),
            trimestre: z.string().max(10).optional(),
            valor: z.number().nullable().optional(),
            aulas: z.number().nullable().optional(),
            faltas: z.number().nullable().optional(),
            percentual: z.number().nullable().optional(),
          })
        )
        .min(1)
        .max(3000),
    })
  )
  .handler(async ({ data, context }) => {
    const db = context.getBase44().asServiceRole;
    const hash = data.hash || hashConteudo(`${data.arquivo}|${data.tipo}|${JSON.stringify(data.linhas)}`);

    const jaImportado = await listarTudo(db.entities.Importacao, { hash, status: "consolidada" }, 5);
    if (jaImportado.length) {
      return {
        ok: true,
        duplicado: true,
        estudantes: 0,
        novos: 0,
        registros: 0,
        conflitos: 0,
        avisos: ["Este arquivo já foi consolidado antes, nada foi duplicado."],
      };
    }

    const cgms = [...new Set(data.linhas.map((l) => l.cgm))];
    const estudantes = await listarTudo(db.entities.Estudante, { cgm: { $in: cgms } });
    const porCgm = new Map(estudantes.map((e) => [e.cgm, e]));

    const novosEstudantes = [];
    for (const linha of data.linhas) {
      if (porCgm.has(linha.cgm)) continue;
      const registro = {
        nome: linha.nome || linha.cgm,
        nome_normalizado: normalizarNome(linha.nome || ""),
        cgm: linha.cgm,
        etapa: data.etapa || "",
        curso: data.curso || linha.curso || "",
        turma: data.turma || linha.turma || "",
        origem: data.arquivo,
      };
      novosEstudantes.push(registro);
      porCgm.set(linha.cgm, registro);
    }

    if (novosEstudantes.length) {
      const criados = await db.entities.Estudante.bulkCreate(novosEstudantes);
      for (const criado of Array.isArray(criados) ? criados : criados?.items || []) {
        if (criado?.cgm) porCgm.set(criado.cgm, criado);
      }
    }

    const auditoria = [];
    let registrosNovos = 0;
    let conflitos = 0;

    if (data.tipo === "notas") {
      const existentes = await listarTudo(db.entities.Nota, { cgm: { $in: cgms } });
      const mapa = new Map(existentes.map((n) => [`${n.cgm}|${n.disciplina}|${n.trimestre}`, n]));
      const criar = [];
      const atualizar = [];

      for (const linha of data.linhas) {
        if (linha.valor === null || linha.valor === undefined) continue;
        const disciplina = linha.disciplina || "Geral";
        const trimestre = linha.trimestre || "1";
        const chave = `${linha.cgm}|${disciplina}|${trimestre}`;
        const atual = mapa.get(chave);
        const estudante = porCgm.get(linha.cgm);

        if (!atual) {
          const registro = {
            cgm: linha.cgm,
            estudante_id: estudante?.id || "",
            nome: linha.nome || estudante?.nome || "",
            disciplina,
            trimestre,
            valor: Number(linha.valor),
            conflito: false,
            origem: data.arquivo,
          };
          criar.push(registro);
          mapa.set(chave, registro);
          continue;
        }

        if (Math.abs(Number(atual.valor) - Number(linha.valor)) < 0.001) continue;

        conflitos += 1;
        if (!atual.conflito) {
          atualizar.push({
            id: atual.id,
            conflito: true,
            valores_conflitantes: `${atual.valor} / ${linha.valor}`,
          });
          atual.conflito = true;
        }
        auditoria.push({
          tipo: "conflito",
          mensagem: `${linha.nome || linha.cgm}: ${disciplina} · ${trimestre}º trimestre divergente (mantido ${atual.valor}, ignorado ${linha.valor}).`,
          cgm: linha.cgm,
          arquivo: data.arquivo,
        });
      }

      registrosNovos = criar.length;
      for (let i = 0; i < criar.length; i += 200) await db.entities.Nota.bulkCreate(criar.slice(i, i + 200));
      for (let i = 0; i < atualizar.length; i += 200) await db.entities.Nota.bulkUpdate(atualizar.slice(i, i + 200));
    } else {
      const existentes = await listarTudo(db.entities.Frequencia, { cgm: { $in: cgms } });
      const mapa = new Map(existentes.map((f) => [`${f.cgm}|${f.disciplina || ""}|${f.trimestre || ""}`, f]));
      const criar = [];
      const atualizar = [];

      for (const linha of data.linhas) {
        if (linha.percentual === null || linha.percentual === undefined) continue;
        const disciplina = linha.disciplina || "";
        const trimestre = linha.trimestre || "";
        const chave = `${linha.cgm}|${disciplina}|${trimestre}`;
        const atual = mapa.get(chave);
        const estudante = porCgm.get(linha.cgm);

        if (!atual) {
          criar.push({
            cgm: linha.cgm,
            estudante_id: estudante?.id || "",
            nome: linha.nome || estudante?.nome || "",
            disciplina,
            trimestre,
            aulas: linha.aulas ?? null,
            faltas: linha.faltas ?? null,
            percentual: Number(linha.percentual),
            origem: data.arquivo,
          });
          continue;
        }

        if (Math.abs(Number(atual.percentual) - Number(linha.percentual)) < 0.01) continue;

        conflitos += 1;
        atualizar.push({ id: atual.id, percentual: Number(linha.percentual), faltas: linha.faltas ?? atual.faltas });
        auditoria.push({
          tipo: "conflito",
          mensagem: `${linha.nome || linha.cgm}: frequência atualizada de ${Math.round(atual.percentual)}% para ${Math.round(linha.percentual)}%.`,
          cgm: linha.cgm,
          arquivo: data.arquivo,
        });
      }

      registrosNovos = criar.length;
      for (let i = 0; i < criar.length; i += 200) await db.entities.Frequencia.bulkCreate(criar.slice(i, i + 200));
      for (let i = 0; i < atualizar.length; i += 200) await db.entities.Frequencia.bulkUpdate(atualizar.slice(i, i + 200));
    }

    const notas = await listarTudo(db.entities.Nota, { cgm: { $in: cgms } });
    const frequencias = await listarTudo(db.entities.Frequencia, { cgm: { $in: cgms } });

    const somaNota = new Map();
    const qtdNota = new Map();
    const somaFreq = new Map();
    const qtdFreq = new Map();
    const conflitosPorCgm = new Map();

    for (const n of notas) {
      somaNota.set(n.cgm, (somaNota.get(n.cgm) || 0) + Number(n.valor || 0));
      qtdNota.set(n.cgm, (qtdNota.get(n.cgm) || 0) + 1);
      if (n.conflito) conflitosPorCgm.set(n.cgm, (conflitosPorCgm.get(n.cgm) || 0) + 1);
    }
    for (const f of frequencias) {
      somaFreq.set(f.cgm, (somaFreq.get(f.cgm) || 0) + Number(f.percentual || 0));
      qtdFreq.set(f.cgm, (qtdFreq.get(f.cgm) || 0) + 1);
    }

    const atualizacoes = [];
    for (const cgm of cgms) {
      const estudante = porCgm.get(cgm);
      if (!estudante?.id) continue;
      const media = qtdNota.get(cgm) ? somaNota.get(cgm) / qtdNota.get(cgm) : null;
      const frequencia = qtdFreq.get(cgm) ? somaFreq.get(cgm) / qtdFreq.get(cgm) : null;
      atualizacoes.push({
        id: estudante.id,
        media: media === null ? null : Number(media.toFixed(2)),
        frequencia: frequencia === null ? null : Number(frequencia.toFixed(1)),
        risco: riscoDe(media, frequencia),
        notas_conflito: conflitosPorCgm.get(cgm) || 0,
      });
    }
    for (let i = 0; i < atualizacoes.length; i += 200) {
      await db.entities.Estudante.bulkUpdate(atualizacoes.slice(i, i + 200));
    }

    const importacao = await db.entities.Importacao.create({
      arquivo: data.arquivo,
      tipo: data.tipo,
      etapa: data.etapa || "",
      curso: data.curso || "",
      turma: data.turma || "",
      status: "consolidada",
      hash,
      total_linhas: data.linhas.length,
      total_estudantes: cgms.length,
      total_registros: registrosNovos,
      total_avisos: auditoria.length,
      mensagem: auditoria.length ? `${auditoria.length} divergência(s) registrada(s)` : "Consolidação sem divergências",
    });

    const registrosAuditoria = auditoria.slice(0, 200).map((a) => ({ ...a, importacao_id: importacao?.id || "" }));
    if (registrosAuditoria.length) await db.entities.Auditoria.bulkCreate(registrosAuditoria);

    return {
      ok: true,
      duplicado: false,
      estudantes: cgms.length,
      novos: novosEstudantes.length,
      registros: registrosNovos,
      conflitos,
      avisos: auditoria.slice(0, 10).map((a) => a.mensagem),
    };
  });
