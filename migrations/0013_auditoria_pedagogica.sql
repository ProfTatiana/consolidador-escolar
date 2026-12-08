CREATE TABLE regras_auditoria_pedagogica (
 codigo TEXT NOT NULL, versao INTEGER NOT NULL CHECK(versao>0),
 titulo TEXT NOT NULL, criterio TEXT NOT NULL, orientacao TEXT NOT NULL,
 estado TEXT NOT NULL DEFAULT 'proposta' CHECK(estado IN ('proposta','validada','retirada')),
 PRIMARY KEY(codigo,versao)
);
CREATE TABLE execucoes_auditoria_pedagogica (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL REFERENCES escolas(id),
 autor_id TEXT NOT NULL REFERENCES usuarios(id), importacao_id TEXT NOT NULL,
 referencia TEXT NOT NULL, cobertura_json TEXT NOT NULL CHECK(json_valid(cobertura_json)),
 estado TEXT NOT NULL DEFAULT 'rascunho' CHECK(estado IN ('rascunho','processando','revisao','concluida','erro')),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(importacao_id,escola_id) REFERENCES importacoes(id,escola_id), UNIQUE(id,escola_id)
);
CREATE TABLE ocorrencias_auditoria_pedagogica (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, execucao_id TEXT NOT NULL,
 codigo TEXT NOT NULL, versao INTEGER NOT NULL, oferta_id TEXT, matricula_id TEXT,
 classificacao TEXT NOT NULL CHECK(classificacao IN ('corrigir','conferir','regular','sem_dados','nao_aplicavel')),
 evidencia_json TEXT NOT NULL CHECK(json_valid(evidencia_json)), chave_origem TEXT NOT NULL,
 FOREIGN KEY(execucao_id,escola_id) REFERENCES execucoes_auditoria_pedagogica(id,escola_id),
 FOREIGN KEY(codigo,versao) REFERENCES regras_auditoria_pedagogica(codigo,versao),
 FOREIGN KEY(oferta_id,escola_id) REFERENCES ofertas_disciplinas(id,escola_id),
 FOREIGN KEY(matricula_id,escola_id) REFERENCES matriculas(id,escola_id),
 UNIQUE(execucao_id,codigo,versao,chave_origem), UNIQUE(id,escola_id)
);
CREATE TABLE revisoes_auditoria_pedagogica (
 id TEXT PRIMARY KEY NOT NULL, escola_id TEXT NOT NULL, ocorrencia_id TEXT NOT NULL,
 autor_id TEXT NOT NULL REFERENCES usuarios(id),
 decisao TEXT NOT NULL CHECK(decisao IN ('confirmada','resolvida','justificada','reaberta')),
 justificativa TEXT NOT NULL CHECK(length(trim(justificativa))>0),
 criado_em TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(ocorrencia_id,escola_id) REFERENCES ocorrencias_auditoria_pedagogica(id,escola_id)
);
CREATE INDEX ocorrencias_auditoria_busca ON ocorrencias_auditoria_pedagogica(escola_id,execucao_id,codigo,classificacao);
CREATE TRIGGER ocorrencias_auditoria_sem_update BEFORE UPDATE ON ocorrencias_auditoria_pedagogica BEGIN SELECT RAISE(ABORT,'Preserve a evidencia original'); END;
CREATE TRIGGER revisoes_auditoria_sem_update BEFORE UPDATE ON revisoes_auditoria_pedagogica BEGIN SELECT RAISE(ABORT,'Registre nova revisao'); END;
CREATE TRIGGER revisoes_auditoria_sem_delete BEFORE DELETE ON revisoes_auditoria_pedagogica BEGIN SELECT RAISE(ABORT,'Historico protegido'); END;
INSERT INTO regras_auditoria_pedagogica(codigo,versao,titulo,criterio,orientacao) VALUES
('R01',1,'Notas em branco','Avaliação aplicada sem nota; verificar exceções','Conferir matrícula e lançamento'),
('R01b',1,'Ingresso durante o ano','Possíveis notas de origem','Conferir com secretaria'),
('R02',1,'Avaliação sem notas','Nenhuma nota lançada','Conferir aplicação'),
('R03',1,'Ordem das avaliações','Recuperação posterior à avaliação vinculada','Conferir datas'),
('R04',1,'Valores','Soma 10 e recuperação equivalente','Conferir valores'),
('R05',1,'Avaliação ou recuperação faltando','Mínimo duas de cada e correspondência; considerar período','Conferir calendário e registros'),
('R06',1,'Duas avaliações no mesmo dia','Mesmo componente e data','Conferir datas'),
('R07',1,'Recuperação sem retomada','Retomada entre avaliação e recuperação','Conferir conteúdo'),
('R08',1,'Aula sem conteúdo','Aceitar número de planejamento','Conferir registro'),
('R09',1,'Conteúdo genérico','Texto curto ou genérico','Conferir conteúdo'),
('R10',1,'Aula sem frequência','Aula sem chamada','Conferir frequência'),
('R11',1,'Tipo de aula','Extracurricular e justificativa conforme referência','Conferir observações'),
('R12',1,'Avaliação e conteúdo','Correspondência de data e tipo de aula','Conferir datas'),
('R13',1,'Frequência abaixo de 75%','Percentual oficial anual do componente','Acompanhar estudante'),
('R15',1,'Trimestre sem visto','Visto pedagógico','Conferir livro'),
('R16',1,'Trimestre fechado sem parecer favorável','Verificar parecer em período encerrado','Conferir parecer'),
('R17',1,'Soma abaixo de 18','Totais oficiais; período aberto provisório','Acompanhar aprendizagem');
