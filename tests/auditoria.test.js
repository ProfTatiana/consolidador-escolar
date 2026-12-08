import {test} from 'node:test';import assert from 'node:assert/strict';import {avaliar} from '../src/auditoria.js';
const c=(r,d)=>avaliar(r,d).classificacao;
test('transferido excluído',()=>assert.equal(c('R01',{transferido:true}),'nao_aplicavel'));
test('ingresso encaminhado',()=>assert.equal(c('R01',{ingressoDuranteAno:true}),'conferir'));
test('nota zero preservada',()=>assert.equal(c('R01',{nota:0,aplicada:true,matriculado:true,transferido:false,remanejado:false,semChamada:false,recuperacaoNotaMaxima:false,ingressoDuranteAno:false}),'regular'));
test('datas coincidentes',()=>assert.equal(c('R06',{datas:['2026-10-01','2026-10-01']}),'conferir'));
test('planejamento aceito',()=>assert.equal(c('R08',{aulaDada:true,planejamento:'12'}),'regular'));
test('frequência ausente',()=>assert.equal(c('R13',{fonteOficial:true,percentual:null}),'sem_dados'));
test('frequência oficial baixa',()=>assert.equal(c('R13',{fonteOficial:true,percentual:73.5}),'conferir'));
test('trimestre aberto',()=>assert.equal(c('R16',{encerrado:false}),'nao_aplicavel'));
test('soma incompleta',()=>assert.equal(c('R17',{fonteOficial:true,totais:[6,6,null]}),'sem_dados'));
test('soma abaixo de 18',()=>assert.equal(c('R17',{fonteOficial:true,totais:[5,5,6]}),'conferir'));

test('R01b cenário',()=>assert.equal(c('R01b',{"ingressoDuranteAno":true}),'conferir'));
test('R01b sem evidência',()=>assert.equal(c('R01b',{}),'sem_dados'));

test('R02 cenário',()=>assert.equal(c('R02',{"coberturaCompleta":true,"notas":[null,null]}),'conferir'));
test('R02 sem evidência',()=>assert.equal(c('R02',{}),'sem_dados'));

test('R03 cenário',()=>assert.equal(c('R03',{"vinculoConfirmado":true,"avaliacao":"2026-10-02","recuperacao":"2026-10-01"}),'conferir'));
test('R03 sem evidência',()=>assert.equal(c('R03',{}),'sem_dados'));

test('R04 cenário',()=>assert.equal(c('R04',{"coberturaCompleta":true,"encerrado":true,"valores":[4,6],"recuperacoes":[{"valor":4,"valorVinculado":4,"vinculoConfirmado":true}]}),'regular'));
test('R04 sem evidência',()=>assert.equal(c('R04',{}),'sem_dados'));

test('R05 cenário',()=>assert.equal(c('R05',{"encerrado":false}),'nao_aplicavel'));
test('R05 sem evidência',()=>assert.equal(c('R05',{}),'sem_dados'));

test('R07 cenário',()=>assert.equal(c('R07',{"vinculoConfirmado":true,"coberturaCompleta":true,"retomadaRegistrada":false}),'conferir'));
test('R07 sem evidência',()=>assert.equal(c('R07',{}),'sem_dados'));

test('R09 cenário',()=>assert.equal(c('R09',{"aulaDada":true,"conteudo":"Atividades","planejamento":""}),'conferir'));
test('R09 sem evidência',()=>assert.equal(c('R09',{}),'sem_dados'));

test('R10 cenário',()=>assert.equal(c('R10',{"aulaDada":true,"chamadaRegistrada":false}),'conferir'));
test('R10 sem evidência',()=>assert.equal(c('R10',{}),'sem_dados'));

test('R11 cenário',()=>assert.equal(c('R11',{"tipo":"Extracurricular","provaParana":true}),'regular'));
test('R11 sem evidência',()=>assert.equal(c('R11',{}),'sem_dados'));

test('R12 cenário',()=>assert.equal(c('R12',{"coberturaCompleta":true,"dataAvaliacao":"2026-10-01","aulas":[{"data":"2026-10-01","tipo":"Avaliação"}]}),'regular'));
test('R12 sem evidência',()=>assert.equal(c('R12',{}),'sem_dados'));

test('R15 cenário',()=>assert.equal(c('R15',{"visto":false}),'conferir'));
test('R15 sem evidência',()=>assert.equal(c('R15',{}),'sem_dados'));
