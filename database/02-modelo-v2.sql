-- V2: aplicar somente depois de 01-schema.sql, em projeto de teste.
begin;
alter table public.estudantes alter column cgm drop not null;
alter table public.estudantes add column identificacao text not null default 'pendente' check(identificacao in ('pendente','confirmada')), add constraint cgm_confirmado check(identificacao <> 'confirmada' or cgm is not null);
create index estudantes_nome_idx on public.estudantes(escola_id,nome_normalizado);
alter table public.importacoes add column status text not null default 'revisao' check(status in ('revisao','consolidada','erro')), add column referencia date, add column tipo_relatorio text, add column arquivo_privado text, add column autor uuid references auth.users, add column esperados integer check(esperados>=0), add column gravados integer check(gravados>=0), add constraint importacao_conferida check(status<>'consolidada' or (esperados is not null and gravados is not null and esperados>0 and esperados=gravados));
alter table public.frequencias rename column percentual to percentual_presenca;
alter table public.frequencias add column percentual_faltas numeric check(percentual_faltas between 0 and 100), add column percentual_semana_atual numeric check(percentual_semana_atual between 0 and 100), add column percentual_semana_anterior numeric check(percentual_semana_anterior between 0 and 100), add column percentual_faltas_amparadas numeric check(percentual_faltas_amparadas between 0 and 100);
-- Nenhum percentual é derivado de aulas, faltas ou outros percentuais.
create unique index frequencia_origem_unica on public.frequencias(matricula_id,disciplina_id,tipo,trimestre,referencia,importacao_id) nulls not distinct;
create table public.perfis_usuarios(usuario_id uuid references auth.users on delete cascade, escola_id uuid references public.escolas, perfil text not null check(perfil in ('administrador','coordenacao','pedagogia','professor')), primary key(usuario_id,escola_id));
create table public.vinculos_usuario_turma(usuario_id uuid references auth.users on delete cascade,turma_id uuid references public.turmas,primary key(usuario_id,turma_id));
create table public.configuracoes_escolares(escola_id uuid primary key references public.escolas, nota_referencia numeric not null default 6 check(nota_referencia between 0 and 10), presenca_referencia numeric not null default 75 check(presenca_referencia between 0 and 100));
create table public.ofertas_disciplinas(id uuid primary key default gen_random_uuid(),turma_id uuid not null references public.turmas,disciplina_id uuid not null references public.disciplinas,unique(turma_id,disciplina_id));
create table public.equivalencias_disciplinas(id uuid primary key default gen_random_uuid(),disciplina_id uuid not null references public.disciplinas,origem text not null,rotulo text not null,unique(disciplina_id,origem,rotulo));
create table public.registros_importados(id uuid primary key default gen_random_uuid(),importacao_id uuid not null references public.importacoes,linha integer not null check(linha>0),conteudo jsonb not null,status text not null default 'pendente' check(status in ('pendente','valido','invalido','duplicado','divergente')),unique(importacao_id,linha));
create table public.avaliacoes(id uuid primary key default gen_random_uuid(),oferta_id uuid not null references public.ofertas_disciplinas,trimestre integer not null check(trimestre between 1 and 3),titulo text not null,data date);
create table public.recuperacoes(id uuid primary key default gen_random_uuid(),avaliacao_id uuid not null references public.avaliacoes,matricula_id uuid not null references public.matriculas,valor numeric check(valor between 0 and 10),referencia date);
create table public.pareceres_descritivos(id uuid primary key default gen_random_uuid(),matricula_id uuid not null references public.matriculas,trimestre integer not null check(trimestre between 1 and 3),texto text not null,autor uuid references auth.users,criado_em timestamptz default now());
create table public.participantes_conselho(conselho_id uuid references public.conselhos,usuario_id uuid references auth.users,primary key(conselho_id,usuario_id));
create table public.auditoria(id uuid primary key default gen_random_uuid(),escola_id uuid not null references public.escolas,autor uuid references auth.users,evento text not null,entidade text not null,registro_id uuid,anterior jsonb,novo jsonb,criado_em timestamptz not null default now());
alter table public.divergencias add column status text not null default 'pendente' check(status in ('pendente','resolvida')),add column resolvido_por uuid references auth.users,add column resolvido_em timestamptz,add constraint resolucao_documentada check(status<>'resolvida' or (nullif(btrim(resolucao),'') is not null and resolvido_por is not null and resolvido_em is not null));
alter table public.intervencoes add column resultado text,add column prioridade text not null default 'media' check(prioridade in ('alta','media','baixa')),add column responsavel_id uuid references auth.users;
-- Integridade por escola: chaves compostas impedem cruzamento de dados.
alter table public.anos_letivos add unique(id,escola_id);
alter table public.cursos add unique(id,escola_id);
alter table public.estudantes add unique(id,escola_id);
alter table public.disciplinas add unique(id,escola_id);
alter table public.importacoes add unique(id,escola_id);
alter table public.turmas add column escola_id uuid;
update public.turmas t set escola_id=a.escola_id from public.anos_letivos a where a.id=t.ano_letivo_id;
alter table public.turmas alter column escola_id set not null,add unique(id,escola_id),add foreign key(ano_letivo_id,escola_id) references public.anos_letivos(id,escola_id),add foreign key(curso_id,escola_id) references public.cursos(id,escola_id);
alter table public.matriculas add column escola_id uuid;
update public.matriculas m set escola_id=t.escola_id from public.turmas t where t.id=m.turma_id;
alter table public.matriculas alter column escola_id set not null,add unique(id,escola_id),add unique(id,turma_id),add foreign key(estudante_id,escola_id) references public.estudantes(id,escola_id),add foreign key(turma_id,escola_id) references public.turmas(id,escola_id);
alter table public.conselhos add unique(id,turma_id);
alter table public.registros_conselho add column turma_id uuid;
update public.registros_conselho r set turma_id=c.turma_id from public.conselhos c where c.id=r.conselho_id;
alter table public.registros_conselho alter column turma_id set not null,add foreign key(conselho_id,turma_id) references public.conselhos(id,turma_id),add foreign key(matricula_id,turma_id) references public.matriculas(id,turma_id);
do $$ declare t text; begin foreach t in array array['notas','frequencias'] loop
execute format('alter table public.%I add column escola_id uuid',t);
execute format('update public.%I x set escola_id=m.escola_id from public.matriculas m where m.id=x.matricula_id',t);
execute format('alter table public.%I alter column escola_id set not null, add foreign key(matricula_id,escola_id) references public.matriculas(id,escola_id), add foreign key(disciplina_id,escola_id) references public.disciplinas(id,escola_id), add foreign key(importacao_id,escola_id) references public.importacoes(id,escola_id)',t);
end loop; end $$;
do $$ declare t text; begin foreach t in array array['perfis_usuarios','vinculos_usuario_turma','configuracoes_escolares','ofertas_disciplinas','equivalencias_disciplinas','registros_importados','avaliacoes','recuperacoes','pareceres_descritivos','participantes_conselho','auditoria'] loop execute format('alter table public.%I enable row level security',t); execute format('revoke all on public.%I from anon, authenticated',t); end loop; end $$;
commit;
