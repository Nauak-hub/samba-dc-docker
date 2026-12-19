# Resultados — Etapa 05: Integração Windows

**Responsável:** JOAO GABRIEL DE OLIVEIRA DEUS

O cliente CLIENTE01 foi integrado ao domínio `lab.test`. A rede, a comunicação com o controlador, a administração gráfica e a autenticação de um funcionário foram verificadas. As capturas registram os resultados de 17/12/2026.

| Verificação | Resultado | Evidência |
|---|---|---|
| Rede IPv4 | 10.55.0.20/24; gateway 10.55.0.1; DNS 10.55.0.10; DHCP desabilitado | [01](01-configuracao-rede-windows.png) |
| Associação ao domínio | CLIENTE01.lab.test, membro de lab.test | [02](02-windows-dominio.png) |
| Comunicação | Ping: 2/2 respostas; descoberta de dc1.lab.test; canal seguro True | [03](03-comunicacao-dominio.png) |
| RSAT | Active Directory Users and Computers mostra as OUs e os objetos do setor TI | [04](04-administracao-rsat.png) |
| Autenticação | lab\joao.ti; LAB.TEST; servidor de logon DC1; tickets Kerberos no cache | [05](05-autenticacao-usuario.png) |
| Validação User | 5 verificações aprovadas; 0 falhas | [06a](06a-validacao-usuario.png) |
| Validação Machine | 16 verificações aprovadas; 0 falhas | [06b](06b-validacao-computador.png) |

## Validação do computador (Machine)

- IP, gateway, DNS IPv4, registro A e registros SRV LDAP e Kerberos: 6 verificações aprovadas.
- Portas TCP 53, 88, 135, 389, 445 e 464: 6 verificações aprovadas.
- Localização do controlador: 1 verificação aprovada.
- Nome CLIENTE01, associação ao domínio e canal seguro: 3 verificações aprovadas.

## Validação do usuário (User)

- Identidade LAB\joao.ti; leitura de NETLOGON; leitura de SYSVOL; obtenção do ticket CIFS; presença do ticket no cache: 5 verificações aprovadas.

**Total das duas execuções documentadas: 21 verificações, 21 aprovações e zero falhas.**

O modo PreJoin contém 13 verificações de preparação para um novo ingresso. Os testes de associação e autenticação acima documentam o estado funcional do cliente integrado. A leitura de NETLOGON e SYSVOL não implica autorização de escrita.
