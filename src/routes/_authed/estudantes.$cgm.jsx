import { createFileRoute, Link } from "@tanstack/react-router";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { ArrowLeft, Download, Loader2, Plus } from "lucide-react";
import { base44 } from "@/api/base44Client";
import RiscoBadge from "@/components/RiscoBadge";
import { Button } from "@/components/ui/button";
import { baixarCsv, formatarData, formatarNota, motivosDe } from "@/lib/escola";

export const Route = createFileRoute("/_authed/estudantes/$cgm")({ component: FichaPage });

const itens = (res) => (Array.isArray(res) ? res : res?.items || []);
const campo =
  "w-full rounded-lg border bg-background px-3 py-2 text-sm outline-none focus:ring-2 focus:ring-ring/40";

function FichaPage() {
  const { cgm } = Route.useParams();
  const queryClient = useQueryClient();
  const [encaminhamento, setEncaminhamento] = useState("");
  const [prioridade, setPrioridade] = useState("alta");
  const [salvando, setSalvando] = useState(false);

  const { data, isLoading } = useQuery({
    queryKey: ["ficha", cgm],
    queryFn: async () => {
      const [estudantes, notas, frequencias, intervencoes] = await Promise.all([
        base44.entities.Estudante.filter({ cgm }, { limit: 1 }),
        base44.entities.Nota.filter({ cgm }, { limit: 300 }),
        base44.entities.Frequencia.filter({ cgm }, { limit: 100 }),
        base44.entities.Intervencao.filter({ cgm }, { sort: "-created_date", limit: 50 }),
      ]);

      const listaNotas = itens(notas);
      const porDisciplina = new Map();
      for (const n of listaNotas) {
        const atual = porDisciplina.get(n.disciplina) || { disciplina: n.disciplina, conflito: false };
        atual[n.trimestre] = n.valor;
        if (n.conflito) atual.conflito = true;
        porDisciplina.set(n.disciplina, atual);
      }

      return {
        estudante: itens(estudantes)[0] || null,
        disciplinas: [...porDisciplina.values()].sort((a, b) => a.disciplina.localeCompare(b.disciplina)),
        frequencias: itens(frequencias),
        intervencoes: itens(intervencoes),
      };
    },
  });

  async function registrar() {
    if (!encaminhamento.trim()) return;
    setSalvando(true);
    try {
      await base44.entities.Intervencao.create({
        estudante_id: data?.estudante?.id || "",
        cgm,
        nome: data?.estudante?.nome || "",
        turma: data?.estudante?.turma || "",
        diagnostico: motivosDe(data?.estudante?.media, data?.estudante?.frequencia),
        encaminhamento: encaminhamento.trim(),
        prioridade,
        status: "aberta",
      });
      setEncaminhamento("");
      await queryClient.invalidateQueries({ queryKey: ["ficha", cgm] });
    } finally {
      setSalvando(false);
    }
  }

  if (isLoading) {
    return (
      <div className="flex h-64 items-center justify-center">
        <Loader2 className="h-6 w-6 animate-spin text-muted-foreground" />
      </div>
    );
  }

  if (!data?.estudante) {
    return (
      <div className="rounded-xl border bg-card p-8 text-center">
        <p className="text-sm font-semibold">Estudante não encontrado</p>
        <Button asChild variant="outline" className="mt-4">
          <Link to="/estudantes">Voltar para a lista</Link>
        </Button>
      </div>
    );
  }

  const est = data.estudante;

  return (
    <>
      <Link
        to="/estudantes"
        className="inline-flex items-center gap-1.5 text-xs font-medium text-muted-foreground hover:text-foreground"
      >
        <ArrowLeft className="h-3.5 w-3.5" /> Estudantes
      </Link>

      <div className="mt-3 rounded-xl border bg-card p-4 shadow-sm sm:p-5">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-2">
              <h1 className="text-lg font-bold sm:text-xl">{est.nome}</h1>
              <RiscoBadge risco={est.risco} />
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              CGM {est.cgm} · {est.etapa || "etapa não informada"} · {est.turma || "sem turma"}
              {est.curso ? ` · ${est.curso}` : ""}
            </p>
            <p className="mt-1 text-[11px] text-muted-foreground">{motivosDe(est.media, est.frequencia)}</p>
          </div>
          <div className="grid grid-cols-3 gap-3 text-center sm:gap-6">
            <div>
              <p className="text-[10px] uppercase tracking-wider text-muted-foreground">Média</p>
              <p className="num font-heading text-xl font-bold">{formatarNota(est.media)}</p>
            </div>
            <div>
              <p className="text-[10px] uppercase tracking-wider text-muted-foreground">Frequência</p>
              <p className="num font-heading text-xl font-bold">
                {est.frequencia === null || est.frequencia === undefined ? "—" : `${Math.round(est.frequencia)}%`}
              </p>
            </div>
            <div>
              <p className="text-[10px] uppercase tracking-wider text-muted-foreground">Divergências</p>
              <p className="num font-heading text-xl font-bold">{est.notas_conflito || 0}</p>
            </div>
          </div>
        </div>
      </div>

      <div className="mt-4 grid gap-4 lg:grid-cols-[1.4fr_1fr]">
        <section className="overflow-hidden rounded-xl border bg-card shadow-sm">
          <h2 className="border-b px-4 py-3 text-sm font-bold">Notas por disciplina e trimestre</h2>
          <div className="overflow-x-auto">
            <table className="w-full min-w-[420px] text-left text-sm">
              <thead className="bg-muted/50 text-[10px] uppercase tracking-wider text-muted-foreground">
                <tr>
                  <th className="px-4 py-2 font-semibold">Disciplina</th>
                  <th className="px-3 py-2 text-right font-semibold">1º</th>
                  <th className="px-3 py-2 text-right font-semibold">2º</th>
                  <th className="px-3 py-2 text-right font-semibold">3º</th>
                </tr>
              </thead>
              <tbody className="divide-y">
                {data.disciplinas.length === 0 && (
                  <tr>
                    <td colSpan={4} className="px-4 py-8 text-center text-xs text-muted-foreground">
                      Nenhuma nota importada para este estudante.
                    </td>
                  </tr>
                )}
                {data.disciplinas.map((d) => (
                  <tr key={d.disciplina}>
                    <td className="px-4 py-2">
                      <span className="font-medium">{d.disciplina}</span>
                      {d.conflito && (
                        <span className="ml-2 rounded bg-warning/15 px-1.5 py-0.5 text-[10px] font-semibold text-warning">
                          divergência
                        </span>
                      )}
                    </td>
                    <td className="num px-3 py-2 text-right">{formatarNota(d["1"])}</td>
                    <td className="num px-3 py-2 text-right">{formatarNota(d["2"])}</td>
                    <td className="num px-3 py-2 text-right">{formatarNota(d["3"])}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>

        <section className="rounded-xl border bg-card p-4 shadow-sm">
          <h2 className="text-sm font-bold">Frequência</h2>
          <p className="mb-3 text-xs text-muted-foreground">Limite mínimo de 75%</p>
          {data.frequencias.length === 0 ? (
            <p className="py-6 text-center text-xs text-muted-foreground">Nenhum registro de frequência.</p>
          ) : (
            <ul className="space-y-2">
              {data.frequencias.map((f) => (
                <li key={f.id} className="flex items-center justify-between gap-2 text-[13px]">
                  <span className="truncate text-muted-foreground">{f.disciplina || "Geral"}</span>
                  <span
                    className={`num font-semibold ${f.percentual < 75 ? "text-danger" : "text-foreground"}`}
                  >
                    {Math.round(f.percentual)}%
                  </span>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <section className="mt-4 rounded-xl border bg-card p-4 shadow-sm">
        <h2 className="text-sm font-bold">Intervenções e encaminhamentos</h2>
        <p className="mb-3 text-xs text-muted-foreground">Registro do que a equipe decidiu para este estudante.</p>

        <div className="grid gap-2 sm:grid-cols-[minmax(0,1fr)_140px_auto]">
          <textarea
            className={`${campo} min-h-[64px] resize-y`}
            placeholder="Ex.: encaminhar para reforço de matemática no contraturno"
            value={encaminhamento}
            onChange={(e) => setEncaminhamento(e.target.value)}
          />
          <select className={campo} value={prioridade} onChange={(e) => setPrioridade(e.target.value)}>
            <option value="alta">Prioridade alta</option>
            <option value="media">Prioridade média</option>
            <option value="baixa">Prioridade baixa</option>
          </select>
          <Button onClick={registrar} disabled={salvando || !encaminhamento.trim()} className="gap-2">
            {salvando ? <Loader2 className="h-4 w-4 animate-spin" /> : <Plus className="h-4 w-4" />}
            Registrar
          </Button>
        </div>

        <ul className="mt-4 divide-y">
          {data.intervencoes.length === 0 && (
            <li className="py-4 text-center text-xs text-muted-foreground">Nenhuma intervenção registrada.</li>
          )}
          {data.intervencoes.map((i) => (
            <li key={i.id} className="py-2.5">
              <div className="flex flex-wrap items-center gap-2">
                <span className="rounded-full bg-muted px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-muted-foreground">
                  {i.prioridade}
                </span>
                <span className="text-[11px] text-muted-foreground">{formatarData(i.created_date)}</span>
              </div>
              <p className="mt-1 text-[13px] leading-snug">{i.encaminhamento}</p>
            </li>
          ))}
        </ul>
      </section>

      <div className="mt-4">
        <Button
          variant="outline"
          className="gap-2"
          onClick={() =>
            baixarCsv(
              `ficha-${est.cgm}.csv`,
              ["Disciplina", "1º trimestre", "2º trimestre", "3º trimestre", "Divergência"],
              data.disciplinas.map((d) => [
                d.disciplina,
                formatarNota(d["1"]),
                formatarNota(d["2"]),
                formatarNota(d["3"]),
                d.conflito ? "sim" : "não",
              ])
            )
          }
        >
          <Download className="h-4 w-4" />
          Baixar ficha em CSV
        </Button>
      </div>
    </>
  );
}
