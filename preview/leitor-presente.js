// Candidatos BI: não inferir nomes truncados, períodos ou colunas invisíveis.
export function lerPresente(paginas){
 const registros=[],avisos=[];const norm=s=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toUpperCase();
 for(const [i,items] of paginas.entries()){
 const a=items.filter(x=>x.str?.trim()&&Array.isArray(x.transform)&&Number.isFinite(x.transform[4])&&Number.isFinite(x.transform[5]));
 const cab=(s)=>a.filter(x=>norm(x.str).includes(s));
 const heads=['CGM','SEMANA ATUAL','SEMANA ANTERIOR'].map(cab);
 const geral=cab('MEDIA GERAL DE');
 if(heads.some(x=>x.length!==1)||geral.length!==1){avisos.push('Página '+(i+1)+': cabeçalhos fragmentados ou ambíguos');continue}
 const [cg,at,ant]=heads.map(x=>x[0]);const ge=geral[0];const xs=[cg,ge,at,ant].map(x=>x.transform[4]);
 if(!xs.every((x,j)=>j===0||x>xs[j-1])){avisos.push('Página '+(i+1)+': ordem das colunas não confirmada');continue}
 const y=Math.min(...[cg,ge,at,ant].map(x=>x.transform[5]));
 const linhas=[];
 for(const c of a.filter(x=>x.transform[5]<y-2&&/^\d{8,12}$/.test(x.str.trim())&&Math.abs(x.transform[4]-xs[0])<55)){
 const l=a.filter(x=>Math.abs(x.transform[5]-c.transform[5])<=2).sort((a,b)=>a.transform[4]-b.transform[4]);
 const pct=l.filter(x=>/^\d{1,3}(?:[,.]\d+)?\s*%$/.test(x.str.trim()));
 const valores=xs.slice(1).map((x,j)=>{const cand=pct.filter(p=>Math.abs(p.transform[4]-x)<Math.min(55,j===0?(xs[2]-x)/2:(x-xs[j])/2));if(cand.length!==1)return null;const n=Number(cand[0].str.replace('%','').trim().replace(',','.'));return n>=0&&n<=100?n:null});
 const nome=l.filter(x=>x.transform[4]<c.transform[4]-10).map(x=>x.str.trim()).join(' ');
 const turma=l.filter(x=>x.transform[4]>c.transform[4]+10&&x.transform[4]<xs[1]-55).map(x=>x.str.trim()).join(' ');
 if(!nome||!turma||valores.some(x=>x===null)){avisos.push('Página '+(i+1)+': linha candidata incompleta ou sobreposta');}
 linhas.push({cgm:c.str.trim(),nome:nome||null,nomeCompleto:false,turma:turma||null,presencaGeral:valores[0],semanaAtual:valores[1],semanaAnterior:valores[2],dataReferencia:null,pagina:i+1,fonte:'BI',status:'pendente_revisao'});
 }
 registros.push(...linhas);
 if(!linhas.length)avisos.push('Página '+(i+1)+': nenhuma linha candidata');
 }
 const vistos=new Set();for(const r of registros){if(vistos.has(r.cgm))avisos.push('CGM repetido: conferir ocorrências');vistos.add(r.cgm)}
 return {registros,avisos,consolidavel:false};
}
