-- Fase 2: estrutura de identidade, sem habilitar acesso à API.
CREATE TABLE usuarios (
 id TEXT PRIMARY KEY NOT NULL,
 nome TEXT NOT NULL CHECK(length(trim(nome))>0),
 email TEXT NOT NULL COLLATE NOCASE UNIQUE,
 ativo INTEGER NOT NULL DEFAULT 0 CHECK(ativo IN (0,1))
);
CREATE TABLE identidades_autenticacao (
 id TEXT PRIMARY KEY NOT NULL,
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 emissor TEXT NOT NULL,
 sujeito TEXT NOT NULL,
 UNIQUE(emissor,sujeito)
);
CREATE TABLE perfis_usuarios (
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 perfil TEXT NOT NULL CHECK(perfil IN ('diretor','coordenacao','pedagogia','professor','secretaria','portaria','responsavel')),
 ativo INTEGER NOT NULL DEFAULT 0 CHECK(ativo IN (0,1)),
 PRIMARY KEY(usuario_id,escola_id,perfil)
);
CREATE TABLE vinculos_usuario_turma (
 usuario_id TEXT NOT NULL,
 escola_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 perfil TEXT NOT NULL DEFAULT 'professor' CHECK(perfil='professor'),
 FOREIGN KEY(usuario_id,escola_id,perfil) REFERENCES perfis_usuarios(usuario_id,escola_id,perfil),
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id),
 PRIMARY KEY(usuario_id,turma_id)
);
CREATE TABLE vinculos_usuario_disciplina (
 usuario_id TEXT NOT NULL,
 escola_id TEXT NOT NULL,
 oferta_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 FOREIGN KEY(usuario_id,turma_id) REFERENCES vinculos_usuario_turma(usuario_id,turma_id),
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id),
 FOREIGN KEY(oferta_id,turma_id) REFERENCES ofertas_disciplinas(id,turma_id),
 PRIMARY KEY(usuario_id,oferta_id)
);
CREATE TABLE solicitacoes_cadastro (
 id TEXT PRIMARY KEY NOT NULL,
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 perfil_solicitado TEXT NOT NULL CHECK(perfil_solicitado IN ('professor','pedagogia','secretaria','portaria','responsavel')),
 status TEXT NOT NULL DEFAULT 'pendente' CHECK(status IN ('pendente','aprovada','recusada')),
 decidido_por TEXT REFERENCES usuarios(id),
 decidido_em TEXT,
 CHECK(status='pendente' OR (decidido_por IS NOT NULL AND decidido_em IS NOT NULL AND decidido_por<>usuario_id))
);
CREATE TABLE auditoria (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT REFERENCES usuarios(id),
 evento TEXT NOT NULL,
 entidade TEXT NOT NULL,
 registro_id TEXT,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TRIGGER auditoria_sem_update BEFORE UPDATE ON auditoria BEGIN SELECT RAISE(ABORT,'Auditoria protegida'); END;
CREATE TRIGGER auditoria_sem_delete BEFORE DELETE ON auditoria BEGIN SELECT RAISE(ABORT,'Auditoria protegida'); END;
CREATE INDEX perfis_escola ON perfis_usuarios(escola_id,perfil,ativo);
CREATE INDEX auditoria_escola_data ON auditoria(escola_id,criado_em);
