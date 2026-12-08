CREATE TABLE catalogo_acoes_melhoria (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 titulo TEXT NOT NULL,
 objetivo TEXT NOT NULL,
 orientacao TEXT NOT NULL,
 ativo INTEGER NOT NULL DEFAULT 1 CHECK(ativo IN (0,1)),
 UNIQUE(id,escola_id)
);
CREATE TABLE sugestoes_semanais (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 catalogo_id TEXT NOT NULL,
 semana TEXT NOT NULL CHECK(date(semana,'+0 days') IS NOT NULL AND date(semana,'+0 days')=semana AND strftime('%w',semana)='1'),
 justificativa TEXT NOT NULL,
 origem TEXT NOT NULL CHECK(origem IN ('indicador_oficial','orientacao_geral')),
 status TEXT NOT NULL DEFAULT 'proposta' CHECK(status IN ('proposta','aprovada','adaptada','adiada','dispensada','concluida')),
 esforco TEXT,
 criterio_avaliacao TEXT NOT NULL,
 FOREIGN KEY(catalogo_id,escola_id) REFERENCES catalogo_acoes_melhoria(id,escola_id),
 UNIQUE(escola_id,semana,catalogo_id), UNIQUE(id,escola_id)
);
CREATE TABLE acompanhamento_acoes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 sugestao_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 registro TEXT NOT NULL,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(sugestao_id,escola_id) REFERENCES sugestoes_semanais(id,escola_id)
);
CREATE INDEX sugestoes_semana_idx ON sugestoes_semanais(escola_id,semana,status);
