// Regras propostas: uso demonstrativo, sem efeitos externos.
const valorValido=n=>typeof n==='number'&&Number.isFinite(n)&&n>=0&&n<=10;
const dataValida=x=>typeof x==='string'&&/^\d{4}-\d{2}-\d{2}$/.test(x)&&Number.isFinite(Date.parse(x))&&new Date(x).toISOString().slice(0,10)===x;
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
 case 'R01b':
 if(typeof d.ingressoDuranteAno!=='boolean')return sem();
 return d.ingressoDuranteAno?out('conferir','Conferir notas de origem com secretaria'):out('nao_aplicavel','Sem ingresso durante o ano');
 case 'R02':
 if(d.coberturaCompleta!==true||!Array.isArray(d.notas)||!d.notas.length||!d.notas.every(n=>n===null||typeof n==='number'&&Number.isFinite(n)&&n>=0&&n<=10))return sem();
 return d.notas.every(n=>n===null)?out('conferir','Nenhuma nota localizada'):out('regular','Há notas registradas');
 case 'R03':
 if(d.vinculoConfirmado!==true||![d.avaliacao,d.recuperacao].every(dataValida))return sem();
 return d.recuperacao>d.avaliacao?out('regular','Recuperação posterior'):out('conferir','Conferir ordem das datas');
 case 'R04':
 if(d.coberturaCompleta!==true||d.encerrado!==true||!Array.isArray(d.valores)||!d.valores.length||!d.valores.every(valorValido)||!Array.isArray(d.recuperacoes)||!d.recuperacoes.every(r=>r&&valorValido(r.valor)&&valorValido(r.valorVinculado)&&r.vinculoConfirmado===true))return sem();
 return Math.abs(d.valores.reduce((a,b)=>a+b,0)-10)>0.000001||d.recuperacoes.some(r=>Math.abs(r.valor-r.valorVinculado)>0.000001)?out('conferir','Conferir valores e vínculos'):out('regular','Valores compatíveis nos registros fornecidos');
 case 'R05':
 if(d.encerrado===false)return out('nao_aplicavel','Trimestre aberto; não concluir falta definitiva');
 if(d.encerrado!==true||d.coberturaCompleta!==true||![d.avaliacoes,d.recuperacoes].every(n=>Number.isInteger(n)&&n>=0)||typeof d.todasVinculadas!=='boolean')return sem();
 return d.avaliacoes<2||d.recuperacoes<2||!d.todasVinculadas?out('conferir','Conferir quantidade e correspondência'):out('regular','Quantidade e correspondência informadas');
 case 'R07':
 if(d.vinculoConfirmado!==true||d.coberturaCompleta!==true||typeof d.retomadaRegistrada!=='boolean')return sem();
 return d.retomadaRegistrada?out('regular','Retomada identificada'):out('conferir','Verificar retomada no conteúdo das aulas');
 case 'R09':
 if(d.aulaDada!==true||typeof d.conteudo!=='string'||!Object.hasOwn(d,'planejamento'))return sem();
 if(typeof d.planejamento==='string'&&d.planejamento.trim())return out('regular','Planejamento informado');
 if(!d.conteudo.trim())return out('nao_aplicavel','Analisar ausência pela R08');
 return /^(aula|atividades?|exercícios?)\s*[.!]?$/iu.test(d.conteudo.trim())?out('conferir','Possível conteúdo genérico'):out('regular','Sem expressão genérica isolada identificada');
 case 'R10':
 if(d.aulaDada!==true||typeof d.chamadaRegistrada!=='boolean')return sem();
 return d.chamadaRegistrada?out('regular','Chamada registrada'):out('conferir','Conferir chamada');
 case 'R11':
 if(typeof d.tipo!=='string'||!d.tipo.trim())return sem();
 if(d.tipo!=='Extracurricular')return out('nao_aplicavel','Não é aula extracurricular');
 if(d.provaParana===true)return out('regular','Prova Paraná informada');
 if(d.provaParana!==false||typeof d.justificativa!=='string')return sem();
 return d.justificativa.trim()?out('conferir','Revisar justificativa informada'):out('conferir','Verificar tipo ou justificativa ausente');
 case 'R12':
 if(d.coberturaCompleta!==true||!dataValida(d.dataAvaliacao)||!Array.isArray(d.aulas)||!d.aulas.every(a=>a&&dataValida(a.data)&&typeof a.tipo==='string'))return sem();
 return d.aulas.some(a=>a.data===d.dataAvaliacao&&a.tipo==='Avaliação')?out('regular','Aula de avaliação localizada'):out('conferir','Conferir data e tipo de aula');
 case 'R15':
 if(typeof d.visto!=='boolean')return sem();
 return d.visto?out('regular','Visto informado'):out('conferir','Conferir visto pedagógico');
 default:return sem();
 }
}
