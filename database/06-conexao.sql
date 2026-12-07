begin;
-- RPC de leitura mínima; nenhuma escrita liberada ao navegador.
create function public.minhas_escolas() returns table(escola_id uuid,nome text,perfil text) language sql stable security definer set search_path='' as $$ select e.id,e.nome,p.perfil from public.perfis_usuarios p join public.escolas e on e.id=p.escola_id where p.usuario_id=auth.uid() $$;
revoke all on function public.minhas_escolas() from public,anon;
grant execute on function public.minhas_escolas() to authenticated;
-- Pareceres e divergências exigem revisão de necessidade de acesso antes de liberar professores.
drop policy leitura_autorizada on public.pareceres_descritivos;
drop policy leitura_autorizada on public.divergencias;
create policy parecer_restrito on public.pareceres_descritivos for select to authenticated using(exists(select 1 from public.matriculas m where m.id=matricula_id and escolar_privado.acesso_escola(m.escola_id)));
create policy divergencia_restrita on public.divergencias for select to authenticated using(exists(select 1 from public.matriculas m where m.id=matricula_id and escolar_privado.acesso_escola(m.escola_id)));
commit;
