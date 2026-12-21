# Evidências e resultados — Etapa 01

Responsável: Mikael dos Santos Gois.

Os testes da infraestrutura, realizados em 16/12/2026, registraram oito verificações aprovadas e zero falhas, tanto na validação inicial quanto após a reinicialização. As capturas de 17/12/2026 apresentam a configuração e o funcionamento da infraestrutura do projeto.

| Evidência | Resultado observado |
|---|---|
| 01-vm-servidor.png | VirtualBox: 3072 MB, 4 vCPUs, VDI de 25 GB. O perfil do VirtualBox indica Ubuntu 24.10, mas o SO instalado é Ubuntu 24.04.5 LTS (evidência 08). |
| 02-vm-cliente.png | 6144 MB, 4 vCPUs, VDI de 80 GB, TPM 2.0, EFI e Secure Boot habilitados. |
| 03-servidor-adaptador-rede.png / 04-cliente-adaptador-rede.png | Ambos conectados à Rede NAT SambaLab, cabo virtual conectado, Intel PRO/1000 MT Desktop. |
| 05-rede-nat-sambalab.png | Rede 10.55.0.0/24, DHCP desabilitado. |
| 06-redirecionamento-ssh.png / 07-acesso-ssh.png | Regra SSH TCP 127.0.0.1:2222 → 10.55.0.10:22; sessão labadmin no dc1. |
| 08-sistema-recursos.png | Ubuntu 24.04.5 LTS, cerca de 2,9 GiB de RAM disponíveis ao SO como capacidade total; partição raiz de 25 G. |
| 09-identificacao-servidor.png | labadmin, dc1, dc1.lab.test e entrada 10.55.0.10 em /etc/hosts. |
| 10-configuracao-rede.png | enp0s3, 10.55.0.10/24, gateway 10.55.0.1, DHCP desabilitado; YAML mantém DNS iniciais 1.1.1.1 e 8.8.8.8. |
| 11-conectividade.png | Ping ao gateway e 1.1.1.1 com 0% de perdas em duas sondas cada; consulta ubuntu.com pelo DNS 10.55.0.10; HTTP/2 200. |
| 12-horario-ssh.png | Relógio sincronizado, NTP ativo e porta TCP 22 em escuta. |
| 13-validacao-infraestrutura.png | Oito verificações [OK], Falhas: 0. |
| validacao.txt / validacao-pos-reboot.txt | Oito verificações [OK] em cada execução; Falhas: 0. |

A documentação da etapa registra a criação do snapshot inicial. A organização dos snapshots e das exportações OVA integra a etapa 06.

Dificuldade registrada no desenvolvimento: perda de comunicação com o gateway durante a transição para IP fixo. A configuração consolidada apresenta a rota correta e a conectividade restabelecida. A ampliação dos recursos do servidor e a regra SSH também estão documentadas nas capturas.
