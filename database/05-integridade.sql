begin;
-- Ambiente de teste vazio. Não modifica percentuais oficiais.
alter table public.importacoes add constraint hash_sha256 check(hash ~ '^[0-9a-f]{64}$');
create unique index importacao_conteudo_unico on public.importacoes(escola_id,hash);
alter table public.ofertas_disciplinas add column escola_id uuid not null, add foreign key(turma_id,escola_id) references public.turmas(id,escola_id), add foreign key(disciplina_id,escola_id) references public.disciplinas(id,escola_id), add unique(id,turma_id);
alter table public.avaliacoes add column turma_id uuid not null, add foreign key(oferta_id,turma_id) references public.ofertas_disciplinas(id,turma_id), add unique(id,turma_id);
alter table public.recuperacoes add column turma_id uuid not null, add foreign key(avaliacao_id,turma_id) references public.avaliacoes(id,turma_id), add foreign key(matricula_id,turma_id) references public.matriculas(id,turma_id);
alter table public.vinculos_usuario_turma add column escola_id uuid not null, add foreign key(turma_id,escola_id) references public.turmas(id,escola_id), add foreign key(usuario_id,escola_id) references public.perfis_usuarios(usuario_id,escola_id);
create function escolar_privado.bloquear_alteracao() returns trigger language plpgsql set search_path='' as $$ begin raise exception 'Registro de origem imutavel'; end $$;
create trigger auditoria_imutavel before update or delete on public.auditoria for each row execute function escolar_privado.bloquear_alteracao();
create trigger notas_origem_imutavel before update or delete on public.notas for each row execute function escolar_privado.bloquear_alteracao();
create trigger frequencias_origem_imutavel before update or delete on public.frequencias for each row execute function escolar_privado.bloquear_alteracao();
create function escolar_privado.conferir_importacao() returns trigger language plpgsql set search_path='' as $$ declare n bigint; begin
if new.status='consolidada' then
select (select count(*) from public.notas where importacao_id=new.id)+(select count(*) from public.frequencias where importacao_id=new.id) into n;
if n=0 or n is distinct from new.esperados or n is distinct from new.gravados then raise exception 'Contagem real de registros incompatível'; end if;
end if; return new; end $$;
create trigger conferir_importacao before insert or update on public.importacoes for each row execute function escolar_privado.conferir_importacao();
create function escolar_privado.bloquear_lote_encerrado() returns trigger language plpgsql set search_path='' as $$ declare s text; begin select status into s from public.importacoes where id=new.importacao_id for update; if s is distinct from 'revisao' then raise exception 'Importacao fora de revisao'; end if; return new; end $$;
create trigger notas_lote before insert on public.notas for each row execute function escolar_privado.bloquear_lote_encerrado();
create trigger frequencias_lote before insert on public.frequencias for each row execute function escolar_privado.bloquear_lote_encerrado();
create function escolar_privado.bloquear_reabertura() returns trigger language plpgsql set search_path='' as $$ begin if old.status='consolidada' then raise exception 'Importacao consolidada imutavel'; end if; return new; end $$;
create trigger importacao_encerrada before update on public.importacoes for each row execute function escolar_privado.bloquear_reabertura();
revoke all on function escolar_privado.bloquear_alteracao(), escolar_privado.conferir_importacao(), escolar_privado.bloquear_lote_encerrado(), escolar_privado.bloquear_reabertura() from public,anon,authenticated;
commit;
