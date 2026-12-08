import test from 'node:test';import assert from 'node:assert/strict';import {lerSere} from '../preview/leitor-sere.js';
const item=(str,x,y)=>({str,transform:[1,0,0,1,x,y]});
const cab=['Num. Chamada','Nome do aluno','Total Faltas','Percentual de Frequência'].map((s,i)=>item(s,[20,100,400,500][i],700));
const row=(n,nome,f,p,y)=>[item(String(n),20,y),item(nome,100,y),item(String(f),400,y),item(p,500,y)];
test('preserva zero, percentual e CGM ausente',()=>{const r=lerSere([[...cab,...row(1,'ESTUDANTE EXEMPLO',0,'100,00 %',680)]]);assert.equal(r.registros[0].faltas,0);assert.equal(r.registros[0].percentual,100);assert.equal(r.registros[0].cgm,null);assert.equal(r.consolidavel,false)});
test('percentual inválido não vira zero',()=>assert.equal(lerSere([[...cab,...row(1,'EXEMPLO',2,'101 %',680)]]).registros.length,0));
test('cabeçalho ausente',()=>assert.equal(lerSere([row(1,'EXEMPLO',2,'90 %',680)]).registros.length,0));
test('chamada repetida exige revisão',()=>assert.ok(lerSere([[...cab,...row(1,'EXEMPLO A',2,'90 %',680),...row(1,'EXEMPLO B',3,'80 %',660)]]).avisos.some(x=>x.includes('repetida'))));
