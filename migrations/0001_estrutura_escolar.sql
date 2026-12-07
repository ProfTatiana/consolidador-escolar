-- Fase 1. IDs gerados pela API. Sem dados reais.
CREATE TABLE escolas (
 id TEXT PRIMARY KEY NOT NULL CHECK(length(trim(id))>0),
 nome TEXT NOT NULL CHECK(length(trim(nome))>0),
 fuso TEXT NOT NULL DEFAULT 'America/Sao_Paulo',
 ativo INTEGER NOT NULL DEFAULT 1 CHECK(ativo IN (0,1))
);
CREATE TABLE anos_letivos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 ano INTEGER NOT NULL CHECK(typeof(ano)='integer' AND ano BETWEEN 2000 AND 2100),
 UNIQUE(escola_id,ano), UNIQUE(id,escola_id)
);
CREATE TABLE cursos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 nome TEXT NOT NULL CHECK(length(trim(nome))>0), modalidade TEXT NOT NULL CHECK(length(trim(modalidade))>0),
 UNIQUE(escola_id,nome,modalidade), UNIQUE(id,escola_id)
);
CREATE TABLE turmas (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 ano_letivo_id TEXT NOT NULL, curso_id TEXT NOT NULL,
 nome TEXT NOT NULL CHECK(length(trim(nome))>0),
 serie INTEGER NOT NULL CHECK(typeof(serie)='integer' AND serie>0),
 turno TEXT NOT NULL CHECK(turno IN ('manha','tarde','noite','integral')),
 FOREIGN KEY(ano_letivo_id,escola_id) REFERENCES anos_letivos(id,escola_id),
 FOREIGN KEY(curso_id,escola_id) REFERENCES cursos(id,escola_id),
 UNIQUE(ano_letivo_id,curso_id,nome,turno), UNIQUE(id,escola_id)
);
CREATE TABLE disciplinas (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 nome TEXT NOT NULL CHECK(length(trim(nome))>0),
 UNIQUE(escola_id,nome), UNIQUE(id,escola_id)
);
CREATE TABLE ofertas_disciplinas (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 turma_id TEXT NOT NULL, disciplina_id TEXT NOT NULL,
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id),
 FOREIGN KEY(disciplina_id,escola_id) REFERENCES disciplinas(id,escola_id),
 UNIQUE(turma_id,disciplina_id), UNIQUE(id,escola_id), UNIQUE(id,turma_id)
);
CREATE TABLE configuracoes_escolares (
 escola_id TEXT PRIMARY KEY NOT NULL REFERENCES escolas(id),
 nota_referencia REAL NOT NULL DEFAULT 6 CHECK(nota_referencia BETWEEN 0 AND 10),
 presenca_referencia REAL NOT NULL DEFAULT 75 CHECK(presenca_referencia BETWEEN 0 AND 100),
 minimo_sugestoes_semanais INTEGER NOT NULL DEFAULT 3 CHECK(typeof(minimo_sugestoes_semanais)='integer' AND minimo_sugestoes_semanais>=3),
 proteger_fim_semana INTEGER NOT NULL DEFAULT 1 CHECK(proteger_fim_semana=1)
);
CREATE INDEX turmas_escola_ano ON turmas(escola_id,ano_letivo_id);
CREATE INDEX ofertas_escola_turma ON ofertas_disciplinas(escola_id,turma_id);
