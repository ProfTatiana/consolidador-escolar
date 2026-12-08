CREATE TABLE mapeamentos_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 oferta_id TEXT NOT NULL, codigo_externo TEXT NOT NULL,
 confirmado_por TEXT REFERENCES usuarios(id), confirmado_em TEXT,
 CHECK((confirmado_por IS NULL)=(confirmado_em IS NULL)),
 FOREIGN KEY(oferta_id,escola_id) REFERENCES ofertas_disciplinas(id,escola_id),
 UNIQUE(escola_id,codigo_externo), UNIQUE(id,escola_id)
);
CREATE TABLE lotes_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT NOT NULL REFERENCES usuarios(id), importacao_id TEXT,
 status TEXT NOT NULL DEFAULT 'rascunho' CHECK(status IN ('rascunho','revisao','aprovado','cancelado')),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(importacao_id,escola_id) REFERENCES importacoes(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE registros_preparados_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, lote_id TEXT NOT NULL,
 mapeamento_id TEXT NOT NULL, matricula_id TEXT NOT NULL,
 tipo TEXT NOT NULL CHECK(tipo IN ('conteudo','avaliacao','nota','frequencia')),
 referencia TEXT NOT NULL, dados_json TEXT NOT NULL CHECK(json_valid(dados_json)),
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','validado','divergente','rejeitado')),
 chave_origem TEXT NOT NULL,
 FOREIGN KEY(lote_id,escola_id) REFERENCES lotes_rco(id,escola_id),
 FOREIGN KEY(mapeamento_id,escola_id) REFERENCES mapeamentos_rco(id,escola_id),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 UNIQUE(lote_id,chave_origem), UNIQUE(id,escola_id)
);
CREATE TABLE revisoes_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, registro_id TEXT NOT NULL,
 revisor_id TEXT NOT NULL REFERENCES usuarios(id),
 decisao TEXT NOT NULL CHECK(decisao IN ('aprovado','ajustes','rejeitado')),
 hash_conteudo TEXT NOT NULL CHECK(length(hash_conteudo)=64 AND hash_conteudo NOT GLOB '*[^0-9a-f]*'),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_preparados_rco(id,escola_id)
);
CREATE TABLE fila_transferencias_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, registro_id TEXT NOT NULL,
 modo TEXT NOT NULL DEFAULT 'manual' CHECK(modo IN ('manual','integracao_autorizada')),
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','cancelado','confirmado','falha')),
 chave_idempotencia TEXT NOT NULL, criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_preparados_rco(id,escola_id),
 UNIQUE(escola_id,chave_idempotencia), UNIQUE(id,escola_id)
);
CREATE TABLE historico_transferencias_rco (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, transferencia_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 evento TEXT NOT NULL CHECK(evento IN ('preparado','exportado','confirmado_manual','confirmado_oficial','falha','cancelado')),
 referencia_externa TEXT, criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(transferencia_id,escola_id) REFERENCES fila_transferencias_rco(id,escola_id)
);
CREATE INDEX lotes_rco_escola_status ON lotes_rco(escola_id,status);
CREATE INDEX registros_rco_lote_status ON registros_preparados_rco(lote_id,status);
CREATE INDEX fila_rco_escola_status ON fila_transferencias_rco(escola_id,status);
CREATE TRIGGER historico_rco_sem_update BEFORE UPDATE ON historico_transferencias_rco BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
CREATE TRIGGER historico_rco_sem_delete BEFORE DELETE ON historico_transferencias_rco BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
