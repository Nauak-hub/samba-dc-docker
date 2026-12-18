# Resultados — Etapa 02: Docker e Samba AD DC

**Responsável:** KAUAN GUTIERREZ SANTOS ESTACIO

## Ambiente

| Item | Valor |
|---|---|
| Sistema base da imagem | Ubuntu 24.04 |
| Docker Engine | 29.10.2 (build 57d3ebd) |
| Docker Compose | v5.8.1 |
| Samba | 4.19.5-Ubuntu |
| Imagem local | `samba-lab-ad-dc:2.0` |
| ID abreviado da imagem | `b0f78ad818fe` |
| Uso de disco da imagem | 384 MB (captura do Docker) |
| Content size | 93,6 MB (captura do Docker) |
| Container | `samba-dc` |
| Projeto Compose | `samba-lab` |
| Domínio DNS / realm | `lab.test` / `LAB.TEST` |
| NetBIOS | `LAB` |
| Controlador | `dc1.lab.test` / `DC1` |
| IP do controlador | `10.55.0.10/24` |
| DNS forwarder | `1.1.1.1` |
| Rede do container | `host` |
| Volumes | `samba-lab_samba_etc`, `samba-lab_samba_data`, `samba-lab_samba_cache` |

## Validação funcional

| Verificação | Inicial | Pós-restart | Pós-reboot |
|---|---|---|---|
| Docker Engine | OK | OK | OK |
| Docker Compose | OK | OK | OK |
| Compose válido | OK | OK | OK |
| Container em execução | OK | OK | OK |
| Versão Samba | OK | OK | OK |
| Papel AD DC | OK | OK | OK |
| Domínio lab.test | OK | OK | OK |
| Conta Administrator | OK | OK | OK |
| Registro A correto | OK | OK | OK |
| Registro LDAP SRV | OK | OK | OK |
| Encaminhamento DNS | OK | OK | OK |
| Volumes persistentes montados | OK | OK | OK |
| **Total** | **12/12** | **12/12** | **12/12** |
| **Falhas** | **0** | **0** | **0** |

Registros: [inicial](validacao.txt), [pós-restart](validacao-pos-restart.txt), [pós-reboot](validacao-pos-reboot.txt). A imagem, as versões e os dados do domínio estão registrados nos demais arquivos TXT deste diretório.

## Evidências visuais

1. [Docker e imagem](01-docker-imagem.png) — versões e imagem local.
2. [Configuração](02-configuracao-docker.png) — arquivos, imagem base, pacotes, serviço e volumes.
3. [Container](03-container-execucao.png) — estado running, versão do Samba e rede host.
4. [Volumes](04-volumes-persistentes.png) — três volumes nomeados e bind mount de backups.
5. [Controlador](05-controlador-dominio.png) — papel AD DC, DNS, realm, compartilhamentos SYSVOL e NETLOGON e informações do domínio.

O controlador permaneceu disponível após restart do container e reinicialização da VM. Os testes de Kerberos, administração de usuários, integração Windows, recuperação e GPO são documentados nas etapas correspondentes.
