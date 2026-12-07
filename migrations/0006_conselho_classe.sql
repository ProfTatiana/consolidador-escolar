CREATE TABLE conselhos (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 trimestre INTEGER NOT NULL CHECK(trimestre IN (1,2,3)),
 tipo TEXT NOT NULL CHECK(tipo IN ('pre_conselho','conselho','acompanhamento')),
 data_reuniao TEXT NOT NULL CHECK(date(data_reuniao,'+0 days') IS NOT NULL AND date(data_reuniao,'+0 days')=data_reuniao),
 status TEXT NOT NULL DEFAULT 'planejado' CHECK(status IN ('planejado','em_andamento','encerrado','cancelado')),
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id),
 UNIQUE(id,escola_id), UNIQUE(id,turma_id)
);
CREATE TABLE participantes_conselho (
 conselho_id TEXT NOT NULL,
 escola_id TEXT NOT NULL,
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 presente INTEGER CHECK(presente IN (0,1)),
 FOREIGN KEY(conselho_id,escola_id) REFERENCES conselhos(id,escola_id),
 PRIMARY KEY(conselho_id,usuario_id)
);
CREATE TABLE registros_conselho (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 conselho_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 matricula_id TEXT,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 diagnostico TEXT NOT NULL,
 encaminhamento TEXT,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(conselho_id,escola_id) REFERENCES conselhos(id,escola_id),
 FOREIGN KEY(conselho_id,turma_id) REFERENCES conselhos(id,turma_id),
 FOREIGN KEY(matricula_id,turma_id) REFERENCES matriculas(id,turma_id),
 UNIQUE(id,escola_id)
);
CREATE TABLE acoes_conselho (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 registro_id TEXT NOT NULL,
 responsavel_id TEXT REFERENCES usuarios(id),
 descricao TEXT NOT NULL,
 prazo TEXT CHECK(prazo IS NULL OR (date(prazo,'+0 days') IS NOT NULL AND date(prazo,'+0 days')=prazo AND strftime('%w',prazo) IN ('1','2','3','4','5'))),
 status TEXT NOT NULL DEFAULT 'planejada' CHECK(status IN ('planejada','em_execucao','concluida','cancelada')),
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_conselho(id,escola_id),
 UNIQUE(id,escola_id)
);
CREATE TABLE acompanhamento_acoes_conselho (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 acao_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 resultado TEXT NOT NULL,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(acao_id,escola_id) REFERENCES acoes_conselho(id,escola_id)
);
CREATE INDEX conselhos_turma_idx ON conselhos(escola_id,turma_id,trimestre);
CREATE INDEX registros_conselho_idx ON registros_conselho(conselho_id,matricula_id);
CREATE INDEX acoes_conselho_idx ON acoes_conselho(escola_id,status,prazo);
