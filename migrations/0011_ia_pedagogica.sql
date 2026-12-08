CREATE TABLE modelos_prompts_pedagogicos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT NOT NULL REFERENCES usuarios(id), titulo TEXT NOT NULL,
 categoria TEXT NOT NULL CHECK(categoria IN ('atividade','exercicios','recuperacao','plano_aula','adaptacao','material_apoio','rubrica')),
 modelo TEXT NOT NULL, ativo INTEGER NOT NULL DEFAULT 1 CHECK(ativo IN (0,1)),
 UNIQUE(id,escola_id)
);
CREATE TABLE solicitacoes_ia_pedagogica (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT NOT NULL REFERENCES usuarios(id), modelo_id TEXT,
 tema TEXT NOT NULL, etapa_ensino TEXT NOT NULL, objetivos TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'rascunho' CHECK(status IN ('rascunho','validada','processando','concluida','erro','cancelada')),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(modelo_id,escola_id) REFERENCES modelos_prompts_pedagogicos(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE materiais_pedagogicos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, solicitacao_id TEXT NOT NULL,
 titulo TEXT NOT NULL, criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(solicitacao_id,escola_id) REFERENCES solicitacoes_ia_pedagogica(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE versoes_materiais_pedagogicos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, material_id TEXT NOT NULL,
 versao INTEGER NOT NULL CHECK(typeof(versao)='integer' AND versao>0),
 conteudo TEXT NOT NULL, origem TEXT NOT NULL CHECK(origem IN ('ia','docente')),
 autor_id TEXT NOT NULL REFERENCES usuarios(id), modelo_ia TEXT,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(material_id,escola_id) REFERENCES materiais_pedagogicos(id,escola_id),
 UNIQUE(material_id,versao), UNIQUE(id,escola_id)
);
CREATE TABLE revisoes_materiais_pedagogicos (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, versao_id TEXT NOT NULL,
 revisor_id TEXT NOT NULL REFERENCES usuarios(id),
 decisao TEXT NOT NULL CHECK(decisao IN ('aprovada','ajustes','reprovada')),
 observacao TEXT, criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(versao_id,escola_id) REFERENCES versoes_materiais_pedagogicos(id,escola_id)
);
CREATE INDEX solicitacoes_ia_autor ON solicitacoes_ia_pedagogica(escola_id,autor_id,status);
CREATE INDEX revisoes_materiais_versao ON revisoes_materiais_pedagogicos(versao_id,criado_em);
CREATE TRIGGER versoes_materiais_sem_update BEFORE UPDATE ON versoes_materiais_pedagogicos BEGIN SELECT RAISE(ABORT,'Crie uma nova versao'); END;
