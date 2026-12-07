# Migrações D1 — fase 1

Sete tabelas de estrutura escolar. IDs textuais gerados pela futura API. Chaves compostas impedem vínculos entre escolas. Modalidade e curso são explícitos inclusive no ensino regular. Referências 6 e 75 são configuráveis, não cálculos de frequência. Três sugestões mínimas e proteção do fim de semana são restrições de configuração, não implementação de agendamento.

Teste local SQLite: python tests/test_estrutura_d1.py (somente memória, dados fictícios). Testes D1 e autorização da API ainda pendentes.

Aplicar primeiro em ambiente local com npx wrangler d1 migrations apply consolidador-escolar-db --local. Após revisão e teste, aplicar remotamente com --remote apenas mediante autorização. Deploy do Worker não aplica migrações automaticamente. Alternativa manual: executar o SQL da migração uma única vez no console D1 vazio; não misturar com Wrangler remoto sem reconciliar histórico de migrações.

Não utilizar dados reais. Nenhuma rota de escrita ou autenticação é habilitada por esta migração. Próximas fases: usuários, auditoria, matrículas, importação e demais módulos.
