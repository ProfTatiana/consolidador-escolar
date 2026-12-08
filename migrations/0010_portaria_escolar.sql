CREATE TABLE crachas_escolares (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, estudante_id TEXT NOT NULL,
 codigo_hash TEXT NOT NULL UNIQUE CHECK(length(codigo_hash)=64 AND codigo_hash NOT GLOB '*[^0-9a-f]*'),
 emitido_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, revogado_em TEXT,
 FOREIGN KEY(estudante_id,escola_id) REFERENCES estudantes(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE dispositivos_portaria (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id), nome TEXT NOT NULL,
 ativo INTEGER NOT NULL DEFAULT 0 CHECK(ativo IN (0,1)), UNIQUE(id,escola_id)
);
CREATE TABLE horarios_entrada_turma (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, turma_id TEXT NOT NULL,
 dia_semana INTEGER NOT NULL CHECK(dia_semana BETWEEN 1 AND 7 AND typeof(dia_semana)='integer'),
 minuto_entrada INTEGER NOT NULL CHECK(minuto_entrada BETWEEN 0 AND 1439 AND typeof(minuto_entrada)='integer'),
 tolerancia_minutos INTEGER NOT NULL DEFAULT 0 CHECK(tolerancia_minutos BETWEEN 0 AND 120 AND typeof(tolerancia_minutos)='integer'),
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id), UNIQUE(turma_id,dia_semana)
);
CREATE TABLE movimentos_portaria (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, matricula_id TEXT NOT NULL,
 dispositivo_id TEXT, operador_id TEXT NOT NULL REFERENCES usuarios(id),
 tipo TEXT NOT NULL CHECK(tipo IN ('entrada','saida')),
 origem TEXT NOT NULL CHECK(origem IN ('leitor','manual')),
 ocorrido_em TEXT NOT NULL, registrado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 atraso_minutos INTEGER CHECK(atraso_minutos IS NULL OR (tipo='entrada' AND atraso_minutos>=0 AND typeof(atraso_minutos)='integer')),
 motivo_manual TEXT, chave_idempotencia TEXT NOT NULL,
 CHECK(origem<>'manual' OR length(trim(coalesce(motivo_manual,'')))>0),
 CHECK(origem<>'leitor' OR dispositivo_id IS NOT NULL),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 FOREIGN KEY(dispositivo_id,escola_id) REFERENCES dispositivos_portaria(id,escola_id),
 UNIQUE(escola_id,chave_idempotencia), UNIQUE(id,escola_id)
);
CREATE TABLE retiradas_estudantes (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, movimento_id TEXT NOT NULL UNIQUE,
 autorizacao_id TEXT NOT NULL REFERENCES autorizacoes_retirada(id),
 conferido_por TEXT NOT NULL REFERENCES usuarios(id), conferido_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(movimento_id,escola_id) REFERENCES movimentos_portaria(id,escola_id)
);
CREATE TABLE visitas_escolares (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 nome TEXT NOT NULL CHECK(length(trim(nome))>0), finalidade TEXT NOT NULL,
 entrada_em TEXT NOT NULL, saida_em TEXT, operador_id TEXT NOT NULL REFERENCES usuarios(id),
 CHECK(saida_em IS NULL OR saida_em>=entrada_em)
);
CREATE TABLE avisos_portaria (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, movimento_id TEXT NOT NULL, notificacao_id TEXT NOT NULL UNIQUE,
 FOREIGN KEY(movimento_id,escola_id) REFERENCES movimentos_portaria(id,escola_id),
 FOREIGN KEY(notificacao_id,escola_id) REFERENCES fila_notificacoes(id,escola_id)
);
CREATE INDEX movimentos_portaria_matricula ON movimentos_portaria(escola_id,matricula_id,ocorrido_em);
CREATE INDEX visitas_escola_entrada ON visitas_escolares(escola_id,entrada_em);
