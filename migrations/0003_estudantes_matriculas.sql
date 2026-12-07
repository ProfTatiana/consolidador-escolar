CREATE TABLE estudantes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 cgm TEXT CHECK(cgm IS NULL OR (length(cgm)>0 AND cgm NOT GLOB '*[^0-9]*')),
 nome_completo TEXT NOT NULL CHECK(length(trim(nome_completo))>0),
 nome_normalizado TEXT NOT NULL CHECK(length(trim(nome_normalizado))>0),
 identificacao TEXT NOT NULL DEFAULT 'pendente' CHECK(identificacao IN ('pendente','confirmada')),
 CHECK(identificacao<>'confirmada' OR cgm IS NOT NULL),
 UNIQUE(escola_id,cgm), UNIQUE(id,escola_id)
);
CREATE TABLE matriculas (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 estudante_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 inicio TEXT NOT NULL CHECK(date(inicio) IS NOT NULL AND date(inicio)=inicio),
 fim TEXT CHECK(fim IS NULL OR (date(fim) IS NOT NULL AND date(fim)=fim AND fim>=inicio)),
 situacao TEXT NOT NULL DEFAULT 'ativo' CHECK(situacao IN ('ativo','transferido','remanejado','encerrado')),
 CHECK((situacao='ativo' AND fim IS NULL) OR (situacao<>'ativo' AND fim IS NOT NULL)),
 FOREIGN KEY(estudante_id,escola_id) REFERENCES estudantes(id,escola_id),
 FOREIGN KEY(turma_id,escola_id) REFERENCES turmas(id,escola_id),
 UNIQUE(estudante_id,turma_id,inicio), UNIQUE(id,escola_id), UNIQUE(id,turma_id)
);
CREATE TABLE historico_matriculas (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 matricula_id TEXT NOT NULL,
 situacao TEXT NOT NULL CHECK(situacao IN ('ativo','transferido','remanejado','encerrado')),
 referencia TEXT NOT NULL CHECK(date(referencia) IS NOT NULL AND date(referencia)=referencia),
 motivo TEXT,
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id)
);
CREATE INDEX estudantes_nome_idx ON estudantes(escola_id,nome_normalizado);
CREATE INDEX matriculas_turma_idx ON matriculas(escola_id,turma_id,situacao);
CREATE INDEX historico_matriculas_idx ON historico_matriculas(matricula_id,referencia);
CREATE TRIGGER historico_matriculas_sem_update BEFORE UPDATE ON historico_matriculas BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
CREATE TRIGGER historico_matriculas_sem_delete BEFORE DELETE ON historico_matriculas BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
