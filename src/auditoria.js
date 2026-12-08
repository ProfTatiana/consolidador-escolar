// Regras propostas: uso demonstrativo, sem efeitos externos.
export function avaliar(codigo,d={}) {
 const out=(classificacao,motivo)=>({codigo,versao:1,classificacao,motivo,provisorio:true});
 const sem=()=>out('sem_dados','Evidência insuficiente');
 switch(codigo){
 case 'R01':
 if(d.transferido===true||d.remanejado===true||d.semChamada===true||d.recuperacaoNotaMaxima===true)return out('nao_aplicavel','Exceção identificada');
 if(d.ingressoDuranteAno===true)return out('conferir','Conferir notas de origem com secretaria');
 if(d.aplicada!==true||d.matriculado!==true||!['transferido','remanejado','semChamada','recuperacaoNotaMaxima','ingressoDuranteAno'].every(k=>d[k]===false)||!Object.hasOwn(d,'nota'))return sem();
 return d.nota===null?out('conferir','Nota ausente; confirmar lançamento'):typeof d.nota==='number'&&Number.isFinite(d.nota)?out('regular','Nota informada'):sem();
 case 'R06':
 if(!Array.isArray(d.datas)||!d.datas.length||!d.datas.every(x=>typeof x==='string'&&/^\d{4}-\d{2}-\d{2}$/.test(x)))return sem();
 return new Set(d.datas).size<d.datas.length?out('conferir','Datas coincidentes no componente'):out('regular','Sem coincidência nas datas fornecidas');
 case 'R08':
 if(d.aulaDada!==true)return sem();
 if(typeof d.planejamento==='string'&&d.planejamento.trim())return out('regular','Planejamento informado');
 if(typeof d.conteudo!=='string'||!Object.hasOwn(d,'planejamento'))return sem();
 return d.conteudo.trim()?out('regular','Conteúdo informado'):out('conferir','Conteúdo não localizado');
 case 'R13':
 if(d.fonteOficial!==true||typeof d.percentual!=='number'||!Number.isFinite(d.percentual)||d.percentual<0||d.percentual>100)return sem();
 return d.percentual<75?out('conferir','Acompanhamento pedagógico; percentual oficial abaixo de 75%'):out('regular','Percentual oficial igual ou superior a 75%');
 case 'R16':
 if(d.encerrado===false)return out('nao_aplicavel','Trimestre aberto');
 if(d.encerrado!==true||typeof d.parecerFavoravel!=='boolean')return sem();
 return d.parecerFavoravel?out('regular','Parecer informado'):out('conferir','Verificar parecer');
 case 'R17':
 if(d.fonteOficial!==true||!Array.isArray(d.totais)||d.totais.length!==3||!d.totais.every(x=>typeof x==='number'&&Number.isFinite(x)&&x>=0&&x<=10))return sem();
 return out(d.totais.reduce((a,b)=>a+b,0)<18?'conferir':'regular','Soma dos totais oficiais; não constitui decisão de aprovação');
 default:return sem();
 }
}
