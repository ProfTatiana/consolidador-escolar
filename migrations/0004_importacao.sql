CREATE TABLE importacoes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 fonte TEXT NOT NULL CHECK(fonte IN ('BI','RCO','SERE')),
 tipo_relatorio TEXT NOT NULL,
 hash_arquivo TEXT NOT NULL CHECK(length(hash_arquivo)=64 AND hash_arquivo NOT GLOB '*[^0-9a-f]*'),
 caminho_privado TEXT,
 referencia TEXT,
 status TEXT NOT NULL DEFAULT 'revisao' CHECK(status IN ('revisao','consolidada','erro')),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE(escola_id,hash_arquivo), UNIQUE(id,escola_id)
);
CREATE TABLE registros_importados (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 importacao_id TEXT NOT NULL,
 chave_origem TEXT NOT NULL,
 dados_json TEXT NOT NULL CHECK(json_valid(dados_json)),
 matricula_id TEXT,
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','validado','divergente','invalido','descartado')),
 FOREIGN KEY(importacao_id,escola_id) REFERENCES importacoes(id,escola_id),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 CHECK(status<>'validado' OR matricula_id IS NOT NULL),
 UNIQUE(importacao_id,chave_origem), UNIQUE(id,escola_id)
);
CREATE TABLE divergencias_importacao (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 registro_id TEXT NOT NULL,
 campo TEXT NOT NULL,
 valor_origem TEXT,
 valor_comparado TEXT,
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','resolvida','justificada')),
 justificativa TEXT,
 resolvido_por TEXT REFERENCES usuarios(id),
 CHECK(status='pendente' OR (resolvido_por IS NOT NULL AND length(trim(coalesce(justificativa,'')))>0)),
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_importados(id,escola_id)
);
CREATE INDEX importacoes_escola_status ON importacoes(escola_id,status);
CREATE INDEX registros_importacao_status ON registros_importados(importacao_id,status);
CREATE INDEX divergencias_escola_status ON divergencias_importacao(escola_id,status);
