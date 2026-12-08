import test from 'node:test';import assert from 'node:assert/strict';import {lerPresente} from '../preview/leitor-presente.js';
const a=(str,x,y)=>({str,transform:[1,0,0,1,x,y]});
const cab=[a('CGM',200,700),a('Média Geral de',500,700),a('Semana Atual',650,690),a('Semana Anterior',800,690)];
const row=[a('EXEMPLO…',20,660),a('1234567890',200,660),a('1º I Tarde',300,660),a('95,80%',500,660),a('0,00%',650,660),a('96,67%',800,660)];
test('percentuais oficiais e CGM textual',()=>{const r=lerPresente([[...cab,...row]]);assert.equal(r.registros[0].cgm,'1234567890');assert.equal(r.registros[0].semanaAtual,0);assert.equal(r.registros[0].presencaGeral,95.8);assert.equal(r.registros[0].nomeCompleto,false);assert.equal(r.consolidavel,false)});
test('coluna ausente fica nula',()=>assert.equal(lerPresente([[...cab,...row.filter(x=>x.str!=='0,00%')]]).registros[0].semanaAtual,null));
test('sem cabeçalho não extrai',()=>assert.equal(lerPresente([row]).registros.length,0));
test('período não inventado',()=>assert.equal(lerPresente([[...cab,...row]]).registros[0].dataReferencia,null));
