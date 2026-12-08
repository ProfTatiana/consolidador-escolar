CREATE TABLE calendario_escolar (
 id TEXT PRIMARY KEY NOT NULL,
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 ano_letivo_id TEXT NOT NULL,
 data TEXT NOT NULL CHECK(date(data,'+0 days') IS NOT NULL AND date(data,'+0 days')=data),
 tipo TEXT NOT NULL CHECK(tipo IN ('letivo','trabalho','feriado','recesso','suspensao')),
 descricao TEXT,
 FOREIGN KEY(ano_letivo_id,escola_id) REFERENCES anos_letivos(id,escola_id),
 UNIQUE(ano_letivo_id,data)
);
CREATE TABLE horarios_profissionais (
 id TEXT PRIMARY KEY NOT NULL,
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 dia_semana INTEGER NOT NULL CHECK(typeof(dia_semana)='integer' AND dia_semana BETWEEN 1 AND 5),
 inicio_minuto INTEGER NOT NULL CHECK(typeof(inicio_minuto)='integer' AND inicio_minuto BETWEEN 0 AND 1439),
 fim_minuto INTEGER NOT NULL CHECK(typeof(fim_minuto)='integer' AND fim_minuto BETWEEN 1 AND 1440 AND fim_minuto>inicio_minuto),
 UNIQUE(usuario_id,escola_id,dia_semana,inicio_minuto)
);
CREATE TABLE afastamentos_profissionais (
 id TEXT PRIMARY KEY NOT NULL,
 usuario_id TEXT NOT NULL REFERENCES usuarios(id),
 escola_id TEXT NOT NULL REFERENCES escolas(id),
 inicio TEXT NOT NULL CHECK(date(inicio,'+0 days') IS NOT NULL AND date(inicio,'+0 days')=inicio),
 fim TEXT NOT NULL CHECK(date(fim,'+0 days') IS NOT NULL AND date(fim,'+0 days')=fim AND fim>=inicio)
);
CREATE INDEX calendario_escola_data ON calendario_escolar(escola_id,data);
CREATE INDEX afastamentos_usuario_data ON afastamentos_profissionais(escola_id,usuario_id,inicio,fim);
