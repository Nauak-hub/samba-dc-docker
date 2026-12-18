# Resultados — Etapa 06: Backup, persistência e testes

Responsável: JEFFERSON PABLO NUNES SANTOS.

## Resultados funcionais

| Verificação | Resultado observado | Evidência |
|---|---|---|
| Monitoramento | Container `samba-dc` ativo; CPU 0,01%; memória 290,5 MiB de 2,924 GiB (9,70%); 59 PIDs; raiz com 35% de uso | [01](01-monitoramento-servidor.png) |
| Backup nativo | Dois arquivos `samba-backup-lab.test-...tar.bz2`, de 1,4 MiB e 1,5 MiB, em 17/12/2026 | [02](02-backups-realizados.png) |
| Backup frio | Dois diretórios de backup em `/var/backups/samba-lab/`, em 17/12/2026 | [02](02-backups-realizados.png) |
| Integridade SHA-256 | `volumes.tar.gz` (2,4 MiB) e `image-id.txt`: OK | [03](03-integridade-sha256.png) |
| Restauração offline | Arquivos essenciais, usuários, grupos e CLIENTE01 recuperados; 3.866 objetos verificados, zero erros | [04](04-teste-restauracao.png) |
| Validação integrada | 6 blocos executados, zero falhas; estrutura AD aprovada; 3.860 objetos verificados no banco ativo, zero erros; CLIENTE01 presente | [05](05-validacao-integrada.png) |
| Snapshots | Histórico com `etapa01-infra-ok`, `etapa02-samba-ok`, `etapa03-dns-kerberos-ok`, `etapa04-ad-ok`, `etapa05-servidor-ok`, `Final` e `Final-Server` | [06](06-snapshots.png) |
| Exportações | `CLIENTE01 - Windows` (28,5 GB) e `DC1 - Samba Server` (2,35 GB), conforme o Explorador de Arquivos | [07](07-exportacoes-vms.png) |

O arquivo `provisionamento-incompleto.tar.gz` mostrado na listagem é um registro do provisionamento anterior e não foi contado como backup nativo do AD.

A recuperação utiliza três volumes temporários e um container sem rede, sem inicializar um segundo controlador. A verificação offline abrange o banco e os objetos recuperados da cópia fria. A validação integrada registra o estado funcional do domínio. Os backups e as exportações das VMs são armazenados privadamente.
