# Resultados — Etapa 03: DNS e Kerberos

**Responsável:** ARIEL ANDRADE CRUZ

## Configuração do laboratório

| Parâmetro | Valor |
|---|---|
| Controlador de domínio | `dc1.lab.test` |
| IP e DNS do Ubuntu | `10.55.0.10` |
| Sufixo DNS | `lab.test` |
| Encaminhador externo do Samba | `1.1.1.1` |
| Realm Kerberos | `LAB.TEST` |
| Registro personalizado | `intranet.lab.test` → `10.55.0.10` |
| Zona reversa | `0.55.10.in-addr.arpa` |
| Registro PTR | `10` → `dc1.lab.test.` |

## Validação DNS e horário

| Verificação | Inicial | Após correção | Após reinicialização |
|---|---|---|---|
| Registro A do DC | OK | OK | OK |
| DNS via TCP | OK | OK | OK |
| LDAP SRV | OK | OK | OK |
| Kerberos SRV UDP | OK | OK | OK |
| Kerberos SRV TCP | OK | OK | OK |
| Encaminhamento externo | OK | OK | OK |
| DNS exclusivo do host | OK | OK | OK |
| Consulta SRV pelo DNS padrão | OK | OK | OK |
| Resolução externa pelo DNS padrão | OK | OK | OK |
| Registro intranet | OK | OK | OK |
| PTR do controlador | OK | OK | OK |
| Horário sincronizado | OK | OK | OK |
| **Total** | **12/12** | **12/12** | **12/12** |
| **Falhas** | **0** | **0** | **0** |

Registros: [inicial](validacao-dns.txt), [após correção](dns-pos-correcao.txt), [após reinicialização](dns-pos-reboot.txt).

## Autenticação Kerberos

| Verificação | Administrator (inicial) | Administrator (pós-reboot) | joao.ti (coleta final) |
|---|---|---|---|
| Obtenção de TGT (`krbtgt/LAB.TEST@LAB.TEST`) | OK | OK | OK |
| Obtenção de ticket CIFS (`cifs/dc1.lab.test@LAB.TEST`) | OK | OK | OK |
| Destruição do cache temporário | OK | OK | OK |
| Falhas informadas pelo script | 0 | 0 | 0 |

Registros: [inicial](validacao-kerberos.txt), [pós-reboot](kerberos-pos-reboot.txt) e [coleta final](04-validacao-servicos.png). A emissão do ticket CIFS comprova a obtenção de credenciais para o serviço, não a leitura efetiva de um compartilhamento SMB.

## Evidências visuais

- [01 — Resolução DNS](01-resolucao-dns.png): resolvedor exclusivo, registros A, PTR e consulta externa.
- [02 — Registros SRV](02-registros-srv.png): descoberta do DC, LDAP (389), Kerberos (88) e Kpasswd (464).
- [03 — Autenticação Kerberos](03-autenticacao-kerberos.png): configuração do cliente, TGT e ticket CIFS de joao.ti.
- [04 — Validação dos serviços](04-validacao-servicos.png): 12 verificações DNS/horário aprovadas e autenticação Kerberos de joao.ti sem falhas.

## Dificuldades e resultados

Durante a implantação, houve falhas de encaminhamento externo e resolução pelo DNS padrão após reinicialização. Os registros após correção e reinicialização demonstram o restabelecimento das consultas, com zero falhas. A configuração final utiliza somente o DNS do Samba no Ubuntu, com encaminhador externo, e descoberta do KDC por registros SRV. O ambiente está preparado para autenticação centralizada e integração dos clientes ao domínio.
