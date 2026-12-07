# Instalação de teste — PostgreSQL 15+ / Supabase
Em projeto vazio, executar 01-schema, 02-modelo-v2, 03-permissoes, 04-testes, 05-integridade, 06-conexao, 07-testes-integridade, nessa ordem. 04 usa hash fictício anterior à restrição SHA-256; não repetir depois de 05. Os scripts não foram executados.
05 pressupõe tabelas novas vazias. Não aplicar em produção sem migração revisada.
Configurar usuários fictícios no Auth e perfis/vínculos por administrador SQL. Copiar integracao/config.example.js para config.js com URL e chave publicável, nunca segredo. Abrir integracao/index.html. O teste de conexão apenas consulta escolas vinculadas.
Escrita pelo navegador continua bloqueada. Pendências: RPC transacional de importação com hash calculado sobre bytes no servidor, armazenamento privado e retenção, testes RLS com múltiplos usuários, revisão de acesso a registros pedagógicos, auditoria automática de operações, resolução estruturada de divergências e integração do importador. A restrição de hash valida formato, não autenticidade. A imutabilidade por trigger não protege contra administrador do banco. Não usar dados reais antes de autorização institucional e testes.

## Perfis administrativos
Após 07, executar 08-perfis-administrativos.sql. Diretor substitui o perfil administrador institucional; diretor e coordenação possuem autoridade equivalente por escola. A função administra_escola será exigida pelas futuras RPC administrativas. Escrita ainda bloqueada; testes de equivalência e isolamento pendentes. Administração técnica do Supabase não é concedida por esses perfis.
