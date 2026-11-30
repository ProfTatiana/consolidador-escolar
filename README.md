📊 Validador e Consolidador Escolar

Aplicação web client-side (100% no navegador, sem necessidade de servidor ou banco de dados) desenvolvida para importar, validar, auditar e consolidar notas trimestrais e registros de frequência escolar a partir de planilhas (.csv, .tsv, .txt), arquivos .pdf ou dados copiados diretamente do Excel/LibreOffice Calc e relatórios de B.I. Educacional (padrão CGM/Paraná).

✨ Funcionalidades

Importação Múltipla (Arquivo ou Copiar/Colar):

Upload direto: Suporte a .csv, .tsv, .txt (com detecção automática de codificação UTF-8 e Windows-1252) e extração tabular de arquivos .pdf via PDF.js.

Área de transferência: Detecção automática de delimitadores (;, \t ou ,).

Formatos Suportados:

Matriz BI (Cabeçalho Duplo): Lê grades de notas por disciplina e trimestre (1º Trimestre, 2º Trimestre, 3º Trimestre e Total), reconciliando nomes de estudantes e disciplinas já carregados.

Relatório de Presença (CGM): Processa percentuais de Média Geral de Presença, Semana Atual, Semana Anterior e Faltas Amparadas, validando identificadores CGM e unicidade de turma.

Tabela Simples: Aceita planilhas lineares contendo Estudante, Turma, Período, Nota e Frequência (ou cálculo automático via colunas Faltas e Aulas).

Auditoria e Consolidação Anual:

Calcula somatórios trimestrais, identifica lançamentos duplicados e verifica divergências entre a soma das notas e a coluna Total informada no BI.

Calcula a frequência anual de forma adaptativa (ponderada pelo total de aulas quando disponível ou média simples/parcial dos percentuais).

Exportação Segura:

Exporta os registros consolidados para .csv (UTF-8 com BOM para compatibilidade com Excel) com proteção contra CSV Injection.

🚀 Como Usar

Online (GitHub Pages)

Acesse a URL publicada do repositório via GitHub Pages.

Clique em Escolher Arquivo (.csv ou .pdf) ou cole os dados na caixa de texto.

Selecione o botão correspondente ao formato importado (Importar Matriz BI, Importar Presença ou Importar Tabela Simples).

Localmente

Não há etapa de compilação (build) ou dependências para instalar. Basta abrir o arquivo index.html diretamente em qualquer navegador moderno (Chrome, Edge, Firefox ou Safari).

🛠️ Tecnologias Utilizadas

HTML5 & JavaScript (ES Modules)

Tailwind CSS (via CDN)

PDF.js (extração de texto e reconstrução de linhas/colunas por coordenadas X/Y)

🔒 Privacidade

Todo o processamento de arquivos, notas e identificadores de estudantes (CGM) ocorre exclusivamente na memória do navegador do usuário. Nenhum dado é enviado para servidores externos.
