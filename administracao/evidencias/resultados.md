# Resultados — Etapa 04: Administração do Active Directory

Responsável: HUGO REIS SANTANA.

Domínio: `lab.test` | Realm: `LAB.TEST` | Controlador: `dc1.lab.test` (`10.55.0.10`) | Container: `samba-dc`.

## Estrutura organizacional

| OU | Grupo de segurança global | Usuários |
|---|---|---|
| TI | GG_TI | joao.ti, maria.ti |
| Administrativo | GG_ADMINISTRATIVO | pedro.adm, ana.adm |
| Financeiro | GG_FINANCEIRO | carlos.fin, julia.fin |

## Validação funcional

| Verificação | Inicial | Após reinicialização |
|---|---:|---:|
| Unidades organizacionais existentes | 3/3 | 3/3 |
| Grupos na OU correspondente | 3/3 | 3/3 |
| Usuários na OU correspondente | 6/6 | 6/6 |
| Associações aos grupos | 6/6 | 6/6 |
| Contas habilitadas | 6/6 | 6/6 |
| Total de aprovações | 24/24 | 24/24 |
| Falhas | 0 | 0 |
| Kerberos de joao.ti (TGT e CIFS) | Aprovado | Aprovado |

Os registros `validacao.txt`, `validacao-pos-reboot.txt`, `kerberos-joao.txt` e `kerberos-pos-reboot.txt` documentam esses resultados. O inventário apresenta as três OUs setoriais, os seis funcionários e seus grupos, além dos objetos padrão do domínio.

O registro de atividades do grupo também indica a conclusão dos testes de desabilitação, reabilitação e redefinição de senha de `maria.ti`, reaplicação dos scripts sem duplicação de objetos e criação do snapshot `etapa04-ad-ok`.

## Capturas

| Arquivo | Conteúdo |
|---|---|
| [01-unidades-organizacionais.png](01-unidades-organizacionais.png) | OUs do domínio |
| [02-usuarios-cadastrados.png](02-usuarios-cadastrados.png) | Contas de funcionários e contas padrão |
| [03-grupos-membros.png](03-grupos-membros.png) | Grupos e seus membros |
| [04-consulta-usuario.png](04-consulta-usuario.png) | Atributos de joao.ti, OU TI, GG_TI e conta habilitada (userAccountControl 512) |
| [05-validacao-ad.png](05-validacao-ad.png) | 24 verificações aprovadas e zero falhas |

## Testes de código

A análise sintática dos seis scripts Bash e os dois cenários do teste de simulação foram aprovados. Consulte [resultado-validacao.txt](../tests/resultado-validacao.txt).
