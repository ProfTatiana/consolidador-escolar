# Automação D1 — etapa inicial

Suspender SQL manual. Os workflows validam SQLite local e consultam apenas metadados remotos; não aplicam migrações. O inventário compara objetos e texto DDL, não certifica equivalência semântica. Migrações 0001–0004 confirmadas manualmente; 0005–0006 pendentes de confirmação. Não executar wrangler d1 migrations apply --remote até reconciliar o histórico. Não inserir dados reais.

Configurar secrets CLOUDFLARE_ACCOUNT_ID e CLOUDFLARE_D1_READ_TOKEN (permissão de leitura D1 na conta pertinente). Nunca compartilhar tokens em chat ou código. Executar D1 - Inventario remoto em Actions, branch main. Se a API de consulta não aceitar o token de leitura, interromper e revisar permissões, sem ampliar automaticamente.

Próxima etapa: revisar inventário, validar equivalência de esquema e histórico, corrigir lacunas por migração adicional, configurar ambiente de aprovação e credencial de escrita separada. A implantação automática existente do Worker é independente. Testes locais não substituem testes D1 ou autorização. Nenhum workflow de escrita remota nesta etapa.
