-- Executar somente em ambiente de teste, como administrador SQL.
-- Todos os registros são revertidos.
begin;
do $$ declare e uuid; a uuid; t uuid; s uuid; m uuid; i uuid; d uuid; begin
insert into public.escolas(nome) values('ESCOLA FICTICIA') returning id into e;
insert into public.anos_letivos(escola_id,ano) values(e,2026) returning id into a;
insert into public.turmas(escola_id,ano_letivo_id,nome,serie,turno) values(e,a,'TESTE',1,'noite') returning id into t;
insert into public.estudantes(escola_id,cgm,nome_completo,nome_normalizado) values(e,null,'ESTUDANTE FICTICIO','ESTUDANTE FICTICIO') returning id into s;
insert into public.estudantes(escola_id,cgm,nome_completo,nome_normalizado) values(e,'0000000001','ESTUDANTE FICTICIO','ESTUDANTE FICTICIO');
insert into public.matriculas(escola_id,estudante_id,turma_id,inicio,situacao) values(e,s,t,'2026-02-01','ativo') returning id into m;
insert into public.disciplinas(escola_id,nome) values(e,'DISCIPLINA TESTE') returning id into d;
insert into public.importacoes(escola_id,origem,arquivo,hash) values(e,'BI','ficticio.pdf','hash-teste') returning id into i;
insert into public.notas(escola_id,matricula_id,disciplina_id,trimestre,valor,importacao_id,referencia) values(e,m,d,1,0,i,'2026-04-01'),(e,m,d,2,null,i,'2026-08-01');
insert into public.frequencias(escola_id,matricula_id,tipo,referencia,aulas,faltas,percentual_presenca,importacao_id) values(e,m,'acumulado','2026-04-01',100,10,78.5,i);
if not exists(select 1 from public.frequencias where importacao_id=i and percentual_presenca=78.5 and percentual_faltas is null) then raise exception 'Percentual oficial alterado'; end if;
begin update public.importacoes set status='consolidada',esperados=1,gravados=0 where id=i; raise exception 'Consolidacao indevida aceita'; exception when check_violation then null; end;
begin insert into public.estudantes(escola_id,cgm,nome_completo,nome_normalizado) values(e,'0000000001','OUTRO','OUTRO'); raise exception 'CGM duplicado aceito'; exception when unique_violation then null; end;
end $$;
rollback;
