CREATE TABLE responsaveis (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 nome TEXT NOT NULL CHECK(length(trim(nome))>0), usuario_id TEXT REFERENCES usuarios(id),
 verificado_por TEXT REFERENCES usuarios(id), verificado_em TEXT,
 CHECK((verificado_por IS NULL)=(verificado_em IS NULL)), UNIQUE(id,escola_id)
);
CREATE TABLE vinculos_responsaveis (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, responsavel_id TEXT NOT NULL, estudante_id TEXT NOT NULL,
 tipo TEXT NOT NULL CHECK(tipo IN ('legal','familiar','outro')), confirmado_por TEXT REFERENCES usuarios(id), confirmado_em TEXT, revogado_em TEXT,
 CHECK((confirmado_por IS NULL)=(confirmado_em IS NULL)),
 FOREIGN KEY(responsavel_id,escola_id) REFERENCES responsaveis(id,escola_id),
 FOREIGN KEY(estudante_id,escola_id) REFERENCES estudantes(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE autorizacoes_retirada (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, vinculo_id TEXT NOT NULL,
 nome_autorizado TEXT NOT NULL CHECK(length(trim(nome_autorizado))>0),
 inicio TEXT NOT NULL, fim TEXT, revogado_em TEXT, validado_por TEXT NOT NULL REFERENCES usuarios(id),
 CHECK(fim IS NULL OR fim>=inicio), FOREIGN KEY(vinculo_id,escola_id) REFERENCES vinculos_responsaveis(id,escola_id)
);
CREATE TABLE canais_responsaveis (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, responsavel_id TEXT NOT NULL,
 canal TEXT NOT NULL CHECK(canal IN ('telegram','email','whatsapp','presencial')),
 destino TEXT, verificado_em TEXT, revogado_em TEXT,
 FOREIGN KEY(responsavel_id,escola_id) REFERENCES responsaveis(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE aceites_comunicacao (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, canal_id TEXT NOT NULL,
 finalidade TEXT NOT NULL, versao_termo TEXT NOT NULL, evento TEXT NOT NULL CHECK(evento IN ('aceite','revogacao')),
 registrado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(canal_id,escola_id) REFERENCES canais_responsaveis(id,escola_id)
);
CREATE TABLE comunicados (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id), autor_id TEXT NOT NULL REFERENCES usuarios(id),
 publico TEXT NOT NULL CHECK(publico IN ('profissionais','comunidade','responsavel_individual')),
 titulo TEXT NOT NULL, corpo TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'rascunho' CHECK(status IN ('rascunho','aprovado','cancelado')),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, UNIQUE(id,escola_id)
);
CREATE TABLE fila_notificacoes (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, comunicado_id TEXT NOT NULL,
 canal_id TEXT, usuario_id TEXT REFERENCES usuarios(id),
 classe TEXT NOT NULL CHECK(classe IN ('profissional','institucional','operacional')),
 agendado_em TEXT NOT NULL, chave_idempotencia TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','processando','enviada','falha','cancelada')),
 CHECK((canal_id IS NULL)<>(usuario_id IS NULL)),
 FOREIGN KEY(comunicado_id,escola_id) REFERENCES comunicados(id,escola_id),
 FOREIGN KEY(canal_id,escola_id) REFERENCES canais_responsaveis(id,escola_id),
 UNIQUE(escola_id,chave_idempotencia), UNIQUE(id,escola_id)
);
CREATE TABLE historico_notificacoes (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, notificacao_id TEXT NOT NULL,
 evento TEXT NOT NULL CHECK(evento IN ('tentativa','aceita_provedor','falha','cancelada')),
 codigo_resultado TEXT, criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(notificacao_id,escola_id) REFERENCES fila_notificacoes(id,escola_id)
);
CREATE INDEX vinculos_responsaveis_estudante ON vinculos_responsaveis(escola_id,estudante_id);
CREATE INDEX fila_notificacoes_status ON fila_notificacoes(status,agendado_em);
CREATE INDEX aceites_canal_data ON aceites_comunicacao(canal_id,registrado_em);
CREATE TRIGGER aceites_sem_update BEFORE UPDATE ON aceites_comunicacao BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
CREATE TRIGGER aceites_sem_delete BEFORE DELETE ON aceites_comunicacao BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
