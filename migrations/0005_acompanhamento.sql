CREATE TABLE notas (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 matricula_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 oferta_id TEXT NOT NULL,
 registro_id TEXT NOT NULL,
 trimestre INTEGER NOT NULL CHECK(trimestre IN (1,2,3)),
 referencia TEXT NOT NULL,
 valor REAL CHECK(valor BETWEEN 0 AND 10),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 FOREIGN KEY(matricula_id,turma_id) REFERENCES matriculas(id,turma_id),
 FOREIGN KEY(oferta_id,turma_id) REFERENCES ofertas_disciplinas(id,turma_id),
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_importados(id,escola_id),
 UNIQUE(registro_id,matricula_id,oferta_id,trimestre,referencia)
);
CREATE TABLE frequencias (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 matricula_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 oferta_id TEXT,
 registro_id TEXT NOT NULL,
 trimestre INTEGER CHECK(trimestre IN (1,2,3)),
 periodo_inicio TEXT,
 referencia TEXT NOT NULL,
 percentual_presenca REAL CHECK(percentual_presenca BETWEEN 0 AND 100),
 percentual_faltas REAL CHECK(percentual_faltas BETWEEN 0 AND 100),
 percentual_semana_atual REAL CHECK(percentual_semana_atual BETWEEN 0 AND 100),
 percentual_semana_anterior REAL CHECK(percentual_semana_anterior BETWEEN 0 AND 100),
 faltas INTEGER CHECK(typeof(faltas)='integer' AND faltas>=0),
 faltas_amparadas INTEGER CHECK(typeof(faltas_amparadas)='integer' AND faltas_amparadas>=0),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 FOREIGN KEY(matricula_id,turma_id) REFERENCES matriculas(id,turma_id),
 FOREIGN KEY(oferta_id,turma_id) REFERENCES ofertas_disciplinas(id,turma_id),
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_importados(id,escola_id)
);
CREATE UNIQUE INDEX frequencias_origem_idx ON frequencias(registro_id,matricula_id,coalesce(oferta_id,''),coalesce(trimestre,0),coalesce(periodo_inicio,''),referencia);
CREATE TABLE avaliacoes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 matricula_id TEXT NOT NULL,
 turma_id TEXT NOT NULL,
 oferta_id TEXT NOT NULL,
 registro_id TEXT,
 titulo TEXT NOT NULL,
 trimestre INTEGER NOT NULL CHECK(trimestre IN (1,2,3)),
 referencia TEXT NOT NULL,
 valor_maximo REAL NOT NULL CHECK(valor_maximo>0),
 resultado REAL CHECK(resultado>=0 AND resultado<=valor_maximo),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 FOREIGN KEY(matricula_id,turma_id) REFERENCES matriculas(id,turma_id),
 FOREIGN KEY(oferta_id,turma_id) REFERENCES ofertas_disciplinas(id,turma_id),
 FOREIGN KEY(registro_id,escola_id) REFERENCES registros_importados(id,escola_id),
 UNIQUE(id,escola_id)
);
CREATE TABLE recuperacoes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 avaliacao_id TEXT NOT NULL,
 referencia TEXT NOT NULL,
 valor_maximo REAL NOT NULL CHECK(valor_maximo>0),
 resultado REAL CHECK(resultado>=0 AND resultado<=valor_maximo),
 FOREIGN KEY(avaliacao_id,escola_id) REFERENCES avaliacoes(id,escola_id)
);
CREATE TABLE intervencoes (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 matricula_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 descricao TEXT NOT NULL,
 referencia TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'planejada' CHECK(status IN ('planejada','em_execucao','concluida','cancelada')),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id)
);
CREATE TABLE pareceres_descritivos (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL,
 matricula_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 trimestre INTEGER CHECK(trimestre IN (1,2,3)),
 referencia TEXT NOT NULL,
 texto TEXT NOT NULL,
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id)
);
CREATE INDEX notas_matricula_idx ON notas(matricula_id,trimestre,referencia);
CREATE INDEX frequencias_matricula_idx ON frequencias(matricula_id,referencia);
CREATE INDEX intervencoes_matricula_idx ON intervencoes(matricula_id,status);
