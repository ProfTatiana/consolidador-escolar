# Requisitos permanentes do Consolidador Escolar

Documento normativo do projeto, não declaração de funcionalidades já implementadas.

## Diretrizes e critérios de aceitação

- R01: reduzir retrabalho, cliques e digitação duplicada; reaproveitar dados autorizados.
- R02: preservar autonomia docente, acessibilidade, linguagem pt-BR e clareza de erros; nunca indicar sucesso sem confirmação.
- R03: não ampliar jornada, impor notificações fora do expediente, vigiar ou classificar profissionais de forma punitiva.
- R04: avaliar cada recurso pelo benefício pedagógico, tempo poupado, simplicidade e segurança; reformular recursos que aumentem burocracia.
- R05: medir coletivamente, antes e depois do piloto, tempo administrativo, preparação de conselhos, erros, duplicidades, tempo pedagógico, satisfação e agilidade de intervenções. Não inventar metas ou resultados medidos.

## Gestão e dados

- R06: assistente de cadastro por perguntas, importação e mapeamento de ano, curso, série, turno, turma, disciplina, horário e professor.
- R07: cadastro individual de professores com aprovação e vínculo; diretor e coordenador com iguais autorizações institucionais; demais perfis limitados às funções e vínculos autorizados.
- R08: identificar estudantes por CGM confirmado e nome completo normalizado; nome não é chave única; ambiguidades exigem conferência humana; preservar histórico de matrículas e transferências.
- R09: importar múltiplos relatórios BI, RCO e SERE; motor determinístico de leitura, validação, deduplicação e mapeamento; preservar fonte, data, período e histórico; bloquear lotes inválidos.
- R10: utilizar percentuais oficiais de presença e faltas fornecidos pela SEED, inclusive indicadores semanais quando disponíveis; não recalcular, estimar ou substituir por médias; distinguir ausência de dado, zero e divergência.
- R11: painel com filtros, cobertura, atualização, avisos e alertas; ficha individual, notas, avaliações, recuperação, frequência, intervenções e divergências; relatórios coletivos e individuais e PDF sob demanda para conselho de classe.
- R12: comparar fontes em períodos equivalentes, sem escolha silenciosa de valor; auditar correções, importações e acessos sensíveis.
- R13: preparar lotes de lançamentos para conferência docente; integração ou robô de escrita no RCO somente por mecanismo oficialmente autorizado, sem armazenar senhas de professores nem contornar autenticação. RCO permanece registro oficial.

## Comunicação e portaria

- R14: central de comunicados internos, destinatários autorizados e confirmação de leitura quando disponível; limitar notificações.
- R15: responsáveis validados pela escola, vínculos, autorizações de retirada com validade e revogação; conferir identidade e autorização vigente antes da liberação.
- R16: leitor de crachá com identificador opaco, QR ou código de barras (tecnologia a definir); registrar entrada, saída e atrasos, impedir duplicidades e prever alternativa manual. Entrada não equivale à presença em aula.
- R17: Telegram inicialmente para notificações privadas e avisos gerais; adesão voluntária, aceite versionado, código temporário de vinculação, revogação e canal alternativo. Grupos não devem receber informações individuais. WhatsApp condicionado à avaliação de custos, regras e privacidade.
- R18: proteger token em secrets, validar webhook, limitar tentativas, registrar falhas e reenvios; não presumir entrega ou leitura; considerar ausência de criptografia ponta a ponta em bots e limites de envio. Não prometer gratuidade integral nem bloqueio absoluto de prints; minimizar exposição e restringir encaminhamento quando possível.

## IA pedagógica

- R19: IA somente para gerar atividades, exercícios, avaliações, gabaritos e materiais pedagógicos, com revisão docente. Não enviar dados pessoais de estudantes à IA, nem permitir acesso ao banco escolar, decisões disciplinares, lançamentos, alterações de frequência, liberação de estudantes ou mensagens autônomas. Automações administrativas usam regras determinísticas.

## Segurança e implantação

- R20: autorização no servidor para cada operação, isolamento por escola e turma, menor privilégio, sessões seguras e auditoria; D1 não oferece RLS PostgreSQL, portanto testar explicitamente a API contra acesso indevido.
- R21: LGPD, ECA, ECA Digital e normas SEED-PR: avaliar aplicabilidade, bases legais, melhor interesse, minimização, retenção, descarte, incidentes, direitos dos titulares, transferências internacionais e necessidade de relatório de impacto com responsáveis institucionais. Aceite de canal não substitui base legal.
- R22: dados fictícios até aprovação institucional e testes; nenhum dado real, segredo ou documento privado no repositório; armazenamento privado, controle de exportações e ambientes separados.
- R23: testar integridade, duplicidades, dados ausentes, permissões entre perfis/escolas, falhas de importação, revogação e comunicação antes de piloto. Validar integração Apps Script/Cloudflare e autorização oficial RCO.
- R24: preservar arquivos e histórico existentes; migrações versionadas e revisadas; documentar decisões, limitações e testes de cada entrega.

## Definições aprovadas pela responsável pelo projeto

- Abrangência: todo o colégio.
- Implantação inicial: cursos técnicos.
- Autenticação docente: e-mail institucional Google e alternativa de e-mail e senha, com aprovação de cadastro e autorização no servidor; vinculação segura de identidades e recuperação de acesso.
- Comunicação com responsáveis: bot privado, canal e grupos, com adesão voluntária, moderação, controle de ingresso e proibição de informações individuais em espaços coletivos.
- RCO: importação de relatórios e preparação de lançamentos; integração automática somente mediante autorização oficial.
- Tecnologia dos crachás: a definir. Escopo da portaria: aprovado conforme P01–P08 abaixo.

## Portaria digital — funcionalidades aprovadas

- P01: registrar entrada com horário, origem e identificação validada.
- P02: registrar saída, distinguindo saída regular de retirada antecipada.
- P03: identificar atrasos conforme horários e tolerância configuráveis, sem converter entrada em frequência oficial.
- P04: notificar chegada em canal privado a responsáveis verificados e aderentes.
- P05: notificar saída nas mesmas condições; registrar falhas e evitar duplicação de mensagens.
- P06: autorização de retirada com conferência humana da identidade, validade, restrições e revogação; crachá ou mensagem não basta para liberar estudante.
- P07: cadastro de visitantes, finalidade, entrada e saída, com dados mínimos e acesso restrito.
- P08: registro manual de contingência para perda de crachá, falhas ou falta de internet; preservar horário original, operador e motivo, reconciliar sem duplicar quando o serviço retornar. Procedimento offline a validar.

Critérios de aceitação propostos: operação simples, sem preenchimento adicional pelo professor; permissões específicas de portaria; auditoria de correções; crachá com identificador opaco; notificações somente após confirmação do registro; alternativa segura em indisponibilidade. Testar com dados fictícios antes do piloto. Tecnologia de leitura permanece aberta (QR, código de barras ou RFID). Não utilizar IA para decisões de portaria.

## Decisões ainda abertas

Tecnologia de crachá, tolerância de atrasos, procedimentos de retirada e visitantes, contingência offline, implementação técnica da autenticação, horários de notificações, regras específicas dos grupos, retenção e modelo D1 ampliado. A expansão após o piloto depende de avaliação de benefícios, segurança e aprovação institucional. Nenhuma dessas escolhas deve ser tratada como implantação concluída.

## Segundo princípio — Melhoria contínua semanal

- R25: apresentar pelo menos três sugestões distintas de melhoria por semana no painel de direção, coordenação e pedagogia, para execução colaborativa com professores.
- R26: utilizar motor determinístico de regras e catálogo revisável de ações, sem IA administrativa; considerar indicadores oficiais, pendências e oportunidades de redução de retrabalho. Se faltarem dados, sugerir ações gerais identificadas como tais, sem inventar diagnósticos.
- R27: cada sugestão deve conter justificativa, objetivo, ação prática, público ou equipe envolvida, esforço estimado e critério de avaliação; gestores podem aprovar, adaptar, adiar ou dispensar sem punição.
- R28: acompanhar situação sugerida, aprovada, em execução, concluída ou dispensada; registrar resultado de forma breve e opcional quando adequado, reaproveitando registros existentes. Não criar ranking individual nem novas exigências de preenchimento docente.
- R29: gerar sugestões de forma idempotente por escola e semana, com acesso autorizado e histórico; evitar repetição injustificada, excesso de alertas e exposição de dados pessoais. Avaliar benefícios coletivos e tempo poupado. Cadência exata e critérios de seleção serão validados no piloto.

Modelagem proposta: catálogo de ações, sugestões semanais e acompanhamento de ações; integrar ao painel e aos registros de intervenção existentes, sem duplicação. Implementação e testes pendentes.

## Terceiro princípio — Descanso e desconexão

- R30: não exigir trabalho, acesso, resposta, revisão ou execução de tarefas profissionais aos sábados e domingos; não penalizar ausência de acesso nesses períodos.
- R31: bloquear agendamento de notificações profissionais e vencimentos de tarefas aos finais de semana; encaminhar comunicados não urgentes ao próximo período de trabalho autorizado, respeitando o fuso local.
- R32: disponibilizar sugestões semanais de melhoria no primeiro dia útil escolar; respeitar jornada, feriados, recessos, férias e afastamentos conforme calendário e vínculos, sem ampliar carga de trabalho.
- R33: permitir processamento técnico automático sem participação humana durante o descanso; não confundir notificações operacionais aos responsáveis com cobranças profissionais. Eventuais procedimentos de emergência e eventos escolares excepcionais dependem de protocolo institucional, sem presumir disponibilidade docente.
- R34: testar calendário, fuso, adiamento de notificações e prazos, ausência de penalização e retomada no próximo período autorizado. Configurações de jornada e calendário devem ser validadas no piloto.
