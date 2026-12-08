// Leitor conservador do SERE: coordenadas PDF.js, sem inferir CGM.
export function lerSere(paginas){
 const norm=s=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toUpperCase();
 const registros=[],avisos=[],chamadas=new Set();
 for(const [i,items] of paginas.entries()){
 const linhas=[];
 for(const a of items.filter(a=>a.str?.trim()&&Array.isArray(a.transform)&&Number.isFinite(a.transform[4])&&Number.isFinite(a.transform[5])).sort((a,b)=>b.transform[5]-a.transform[5])){
 let l=linhas.find(l=>Math.abs(l.y-a.transform[5])<=2);if(!l){l={y:a.transform[5],it:[]};linhas.push(l)}l.it.push(a)}
 for(const l of linhas)l.it.sort((a,b)=>a.transform[4]-b.transform[4]);
 const txt=l=>l.it.map(a=>a.str.trim()).join(' ');
 const cab=linhas.find(l=>{const t=norm(txt(l));return t.includes('CHAMADA')&&t.includes('NOME DO ALUNO')&&t.includes('TOTAL FALTAS')&&t.includes('PERCENTUAL DE FREQUENCIA')});
 if(!cab){avisos.push('Página '+(i+1)+': cabeçalho não reconhecido');continue}
 const pos=pal=>cab.it.find(a=>norm(a.str).includes(pal))?.transform[4];
 const x=[pos('CHAMADA'),pos('NOME DO ALUNO'),pos('TOTAL FALTAS'),pos('PERCENTUAL DE FREQUENCIA')];
 if(x.some(v=>!Number.isFinite(v))||!x.every((v,j)=>j===0||v>x[j-1])){avisos.push('Página '+(i+1)+': colunas ambíguas');continue}
 // Limites entre cabeçalhos: conservadores, exigem calibração por modelo.
 const limites=[(x[0]+x[1])/2,(x[1]+x[2])/2,(x[2]+x[3])/2];
 for(const l of linhas.filter(l=>l.y<cab.y-2)){
 const c=['','','',''];for(const a of l.it){const p=a.transform[4];const k=limites.filter(v=>p>=v).length;c[k]+=(c[k]?' ':'')+a.str.trim()}
 if(!/^\d+$/.test(c[0]))continue;
 const pct=c[3].match(/^(\d{1,3}(?:[,.]\d+)?)\s*%$/);
 if(!c[1]||!/^\d+$/.test(c[2])||!pct){avisos.push('Página '+(i+1)+': chamada '+c[0]+' com colunas incompletas');continue}
 const percentual=Number(pct[1].replace(',','.'));if(percentual>100){avisos.push('Percentual inválido na página '+(i+1));continue}
 const chamada=Number(c[0]);if(chamadas.has(chamada)){avisos.push('Chamada repetida: '+chamada+'; conferir todas as ocorrências')}
 chamadas.add(chamada);registros.push({chamada,nome:c[1],cgm:null,faltas:Number(c[2]),percentual,percentualOriginal:c[3],fonte:'SERE',pagina:i+1,y:l.y,status:'pendente_identificacao'})
 }}
 const texto=paginas.flat().map(a=>a.str||'').join(' ').replace(/\s+/g,' ');
 const extrair=re=>texto.match(re)?.[1]?.trim()||null;
 const metadados={data:extrair(/\bData\s*:?\s*(\d{2}\/\d{2}\/\d{4})/i),curso:extrair(/Curso:\s*(.*?)\s*(?:Carga Horária|Seriação:)/i),serie:extrair(/Seriação:\s*(.*?)\s*Turma:/i),turma:extrair(/Turma:\s*(.*?)\s*Turno:/i),turno:extrair(/Turno:\s*(Manhã|Tarde|Noite|Integral)/i)};
 if(Object.values(metadados).some(v=>v===null))avisos.push('Metadados incompletos; conferir manualmente');
 return {registros,avisos,metadados,consolidavel:false};
}
