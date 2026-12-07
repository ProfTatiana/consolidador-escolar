-- Executar como administrador em ambiente fictício após 05 e 06.
begin;
do $$ declare e uuid; a uuid; t uuid; s uuid; m uuid; i uuid; begin
insert into public.escolas(nome) values('ESCOLA FICTICIA') returning id into e;
insert into public.anos_letivos(escola_id,ano) values(e,2026) returning id into a;
insert into public.turmas(escola_id,ano_letivo_id,nome,serie,turno) values(e,a,'TESTE',1,'noite') returning id into t;
insert into public.estudantes(escola_id,nome_completo,nome_normalizado) values(e,'FICTICIO','FICTICIO') returning id into s;
insert into public.matriculas(escola_id,estudante_id,turma_id,inicio,situacao) values(e,s,t,'2026-02-01','ativo') returning id into m;
insert into public.importacoes(escola_id,origem,arquivo,hash) values(e,'BI','teste.pdf',repeat('a',64)) returning id into i;
begin update public.importacoes set status='consolidada',esperados=1,gravados=1 where id=i; raise exception 'FALHA: lote vazio aceito'; exception when raise_exception then if sqlerrm <> 'Contagem real de registros incompatível' then raise; end if; end;
insert into public.frequencias(escola_id,matricula_id,tipo,referencia,aulas,faltas,percentual_presenca,importacao_id) values(e,m,'acumulado','2026-04-01',100,10,78.5,i);
update public.importacoes set status='consolidada',esperados=1,gravados=1 where id=i;
if not exists(select 1 from public.frequencias where importacao_id=i and percentual_presenca=78.5 and percentual_faltas is null) then raise exception 'FALHA: percentual oficial'; end if;
begin update public.frequencias set percentual_presenca=90 where importacao_id=i; raise exception 'FALHA: origem alterada'; exception when raise_exception then if sqlerrm <> 'Registro de origem imutavel' then raise; end if; end;
end $$;
rollback;
