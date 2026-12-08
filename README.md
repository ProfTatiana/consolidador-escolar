# Consolidador Escolar

**Menos burocracia. Mais educação.**

Plataforma em desenvolvimento para simplificar processos escolares, melhorar as condições de trabalho e ampliar o tempo dedicado ao ensino, ao acompanhamento e à aprendizagem dos estudantes.

## Diretrizes permanentes

- Registrar uma vez e reaproveitar informações quando autorizado.
- Automatizar tarefas repetitivas, não decisões pedagógicas.
- Preservar autonomia docente, privacidade, acessibilidade e segurança.
- Medir benefícios coletivos sem vigilância ou classificação punitiva dos profissionais.

Leia o [Manifesto](MANIFESTO.md) e os [Requisitos](REQUISITOS.md), que orientam todas as mudanças futuras.

## Estado atual e arquitetura

O protótipo HTML existente importa CSV, TSV, TXT, PDF (PDF.js) e dados copiados, com validação, consolidação e exportação CSV. Pode ser aberto localmente ou pelo GitHub Pages. É uma versão legada de processamento no navegador, usada apenas com dados fictícios. A frequência é exibida exatamente como informada nos relatórios oficiais (SEED), trimestre a trimestre, sem recálculo, média ou ponderação, conforme os requisitos atuais. Seu comportamento será substituído pela nova arquitetura (Apps Script, Workers e D1) e deve passar por validação antes de qualquer uso institucional.

A arquitetura proposta utiliza Google Apps Script como interface e URL, Cloudflare Workers como API, D1 (SQLite) como banco, Access como opção de autenticação a validar, R2 privado para documentos e Workers AI exclusivamente para geração de atividades. GitHub mantém o código. Os scripts PostgreSQL anteriores permanecem como referência, não são migrações D1.

O deploy do Worker, o binding DB e a consulta SQL direta no D1 foram confirmados pela usuária. A rota /health foi preparada, mas a comunicação efetiva Worker–D1, a autenticação, as migrações e os controles de acesso ainda precisam ser testados. Endereços públicos do Worker permanecem desabilitados na configuração atual.

## Prioridades

1. Segurança, autenticação e cadastro/importação de turmas.
2. Motor de leitura BI, RCO e SERE, painel e ficha individual.
3. Relatórios e conselho de classe.
4. Comunicação interna e IA pedagógica.
5. Telegram, responsáveis e portaria digital.
6. Integração de lançamentos com RCO somente mediante autorização oficial; WhatsApp após avaliação de custos e privacidade.

## Uso responsável

Ambiente de desenvolvimento: somente dados fictícios. Não publicar dados escolares reais, credenciais, tokens ou documentos privados no GitHub. A implantação institucional depende de aprovação competente, avaliação de proteção de dados e testes de segurança. O RCO permanece como registro oficial.

## Desenvolvimento

O protótipo legado está em index.html; preview/ contém a versão experimental; database/ preserva os scripts PostgreSQL; src/index.js e wrangler.jsonc configuram o Worker. A nova estrutura D1 ainda será implementada. Consulte LICENSE para os termos de licenciamento.

## Segundo princípio — Melhoria contínua

Apresentar semanalmente pelo menos três sugestões de melhoria do trabalho no painel de gestores e pedagogos, para execução colaborativa com professores. Priorizar benefícios pedagógicos e redução de retrabalho, sem cobrança punitiva. Ver R25–R29 em REQUISITOS.md.

## Terceiro princípio — Respeito ao descanso e à vida pessoal

Sábados e domingos são destinados ao descanso e às atividades pessoais livremente escolhidas. O sistema não deve exigir trabalho, acesso, respostas ou cumprimento de prazos nesses períodos. Ver R30–R34 em REQUISITOS.md.
