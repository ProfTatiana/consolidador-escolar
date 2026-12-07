-- Acesso inicial somente leitura, com escopo escolar e de turma.
-- Escrita permanece bloqueada até RPC transacional e testes.
begin;
create schema if not exists escolar_privado;
revoke all on schema escolar_privado from public;
grant usage on schema escolar_privado to authenticated;
create function escolar_privado.acesso_escola(e uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.perfis_usuarios p where p.usuario_id=auth.uid() and p.escola_id=e and p.perfil in ('administrador','coordenacao','pedagogia')) $$;
create function escolar_privado.acesso_turma(t uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.turmas x join public.perfis_usuarios p on p.escola_id=x.escola_id where x.id=t and p.usuario_id=auth.uid() and (p.perfil in ('administrador','coordenacao','pedagogia') or exists(select 1 from public.vinculos_usuario_turma v where v.usuario_id=p.usuario_id and v.turma_id=x.id))) $$;
create function escolar_privado.acesso_matricula(m uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.matriculas x where x.id=m and escolar_privado.acesso_turma(x.turma_id)) $$;
revoke all on all functions in schema escolar_privado from public,anon;
grant execute on all functions in schema escolar_privado to authenticated;
grant select on public.turmas,public.matriculas,public.estudantes,public.notas,public.frequencias,public.conselhos,public.registros_conselho,public.intervencoes,public.divergencias,public.pareceres_descritivos to authenticated;
create policy turma_leitura on public.turmas for select to authenticated using(escolar_privado.acesso_turma(id));
create policy matricula_leitura on public.matriculas for select to authenticated using(escolar_privado.acesso_turma(turma_id));
create policy estudante_leitura on public.estudantes for select to authenticated using(escolar_privado.acesso_escola(escola_id) or exists(select 1 from public.matriculas m where m.estudante_id=estudantes.id and escolar_privado.acesso_turma(m.turma_id)));
create policy conselho_leitura on public.conselhos for select to authenticated using(escolar_privado.acesso_turma(turma_id));
do $$ declare t text; begin foreach t in array array['notas','frequencias','registros_conselho','intervencoes','divergencias','pareceres_descritivos'] loop execute format('create policy leitura_autorizada on public.%I for select to authenticated using(escolar_privado.acesso_matricula(matricula_id))',t); end loop; end $$;
commit;
