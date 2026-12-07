begin;
-- Diretor e coordenação têm a mesma autoridade institucional.
alter table public.perfis_usuarios drop constraint perfis_usuarios_perfil_check;
update public.perfis_usuarios set perfil='diretor' where perfil='administrador';
alter table public.perfis_usuarios add constraint perfis_usuarios_perfil_check check(perfil in ('diretor','coordenacao','pedagogia','professor'));
create or replace function escolar_privado.acesso_escola(e uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.perfis_usuarios p where p.usuario_id=auth.uid() and p.escola_id=e and p.perfil in ('diretor','coordenacao','pedagogia')) $$;
create or replace function escolar_privado.acesso_turma(t uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.turmas x join public.perfis_usuarios p on p.escola_id=x.escola_id where x.id=t and p.usuario_id=auth.uid() and (p.perfil in ('diretor','coordenacao','pedagogia') or exists(select 1 from public.vinculos_usuario_turma v where v.usuario_id=p.usuario_id and v.turma_id=x.id))) $$;
create function escolar_privado.administra_escola(e uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.perfis_usuarios p where p.usuario_id=auth.uid() and p.escola_id=e and p.perfil in ('diretor','coordenacao')) $$;
revoke all on function escolar_privado.administra_escola(uuid) from public,anon;
grant execute on function escolar_privado.administra_escola(uuid) to authenticated;
-- Funções futuras de escrita administrativa devem exigir administra_escola.
-- Nenhuma permissão de escrita concedida nesta migração.
commit;
