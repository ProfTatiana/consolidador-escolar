# Desenvolvimento independente do Base44

A versão estática em index.html e preview/index.html permanece intacta.
A migração 01-schema.sql é uma proposta inicial para um projeto Supabase vazio. Não foi executada. RLS habilitada e acesso de anon/authenticated revogado por padrão. Não há credenciais nem dados reais.

Pendências antes de conectar o frontend: validar integridade entre escolas e turmas, regras de matrícula, deduplicação de frequência, registros de origem divergentes, perfis e políticas por escola/turma, funções transacionais de importação, testes de isolamento e autorização institucional. Não usar dados reais até concluir essas etapas.
