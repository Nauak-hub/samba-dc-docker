# Samba AD DC com Docker

**Grupo 1 — Samba-DC em container**  
Instituto Federal de Sergipe (IFS) — Campus Itabaiana  
Bacharelado em Ciência da Computação | Implementação e Administração de Servidores  
2026

Projeto acadêmico de implantação de um controlador de domínio Active Directory (AD DC) com Samba em um container Docker, executado em Ubuntu Server e integrado a um cliente Windows 11 Pro. O laboratório demonstra administração centralizada de identidades, DNS, autenticação Kerberos, políticas de grupo, persistência e recuperação de dados.

![Ubuntu Server 24.04 LTS](https://img.shields.io/badge/Ubuntu-24.04%20LTS-E95420?logo=ubuntu&logoColor=white) ![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white) ![Samba](https://img.shields.io/badge/Samba-4.19.5-555555) ![Windows](https://img.shields.io/badge/Windows-11%20Pro-0078D4) ![Projeto](https://img.shields.io/badge/Projeto-Acadêmico-555555)

## Sumário

- [Objetivos](#objetivos)
- [Equipe e responsabilidades](#equipe-e-responsabilidades)
- [Arquitetura](#arquitetura)
- [Configuração do ambiente](#configuração-do-ambiente)
- [Contas e organização do domínio](#contas-e-organização-do-domínio)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Roteiro de instalação](#roteiro-de-instalação)
- [Resultados e evidências](#resultados-e-evidências)
- [Dificuldades e soluções](#dificuldades-e-soluções)
- [Demonstração prática](#demonstração-prática)
- [Documentação técnica](#documentação-técnica)
- [Vídeos individuais](#vídeos-individuais)
- [Máquinas virtuais](#máquinas-virtuais)
- [Segurança e manutenção](#segurança-e-manutenção)
- [Contribuições no GitHub](#contribuições-no-github)
- [Conclusão](#conclusão)
- [Referências](#referências)

## Objetivos

### Objetivo geral

Implementar e administrar um controlador de domínio Samba AD DC em ambiente containerizado, demonstrando sua instalação, funcionamento e integração com computadores e usuários Windows.

### Objetivos específicos

- Configurar uma infraestrutura virtualizada com rede privada, endereçamento estático, SSH e sincronização de horário.
- Construir uma imagem Docker personalizada para o Samba e preservar os dados por meio de volumes nomeados.
- Configurar DNS interno, encaminhamento de consultas externas e autenticação Kerberos.
- Automatizar a criação de unidades organizacionais, grupos de segurança e contas de funcionários.
- Integrar um cliente Windows 11 Pro ao domínio, validar o canal seguro e administrar objetos por meio do RSAT.
- Implementar estratégias de backup, verificação de integridade e recuperação isolada.
- Aplicar políticas de grupo de usuário por setor e verificar seus efeitos.
- Documentar os procedimentos de instalação, códigos-fonte, receitas de containers, testes, evidências e contribuições individuais.

## Equipe e responsabilidades

**Responsável pelo grupo:** ARIEL ANDRADE CRUZ.

| Etapa | Integrante | Responsabilidade | Código e evidências |
| :---: | --- | --- | --- |
| 01 | MIKAEL DOS SANTOS GOIS | Infraestrutura Linux | [infraestrutura/](infraestrutura/) |
| 02 | KAUAN GUTIERREZ SANTOS ESTACIO | Docker e Samba AD DC | [docker/](docker/) |
| 03 | ARIEL ANDRADE CRUZ | DNS e Kerberos | [servicos/](servicos/) |
| 04 | HUGO REIS SANTANA | Administração do Active Directory | [administracao/](administracao/) |
| 05 | JOAO GABRIEL DE OLIVEIRA DEUS | Integração Windows | [cliente/](cliente/) |
| 06 | JEFFERSON PABLO NUNES SANTOS | Backup, persistência e recuperação | [manutencao/](manutencao/) |
| 07 | JOÃO VICTOR ALMEIDA SANTOS PASCON | GPO e segurança do domínio | [seguranca/](seguranca/) |

A divisão corresponde às contribuições técnicas individuais. A apresentação prática é integrada: os serviços e objetos criados em uma etapa são utilizados pelas etapas seguintes.

## Arquitetura

```mermaid
flowchart TB
    H["Computador físico Windows / VirtualBox"]
    N["Rede NAT SambaLab — 10.55.0.0/24"]
    I["Internet / DNS externo 1.1.1.1"]
    H --- N
    N --- I
    subgraph U["DC1 — Ubuntu Server 24.04 LTS — 10.55.0.10"]
        D["Docker Engine + Compose"]
        S["Samba AD DC — samba-dc"]
        V1[("samba_etc")]
        V2[("samba_data")]
        V3[("samba_cache")]
        D --> S
        S --- V1
        S --- V2
        S --- V3
    end
    subgraph W["CLIENTE01 — Windows 11 Pro — 10.55.0.20"]
        C["Cliente lab.test / RSAT / GPMC"]
    end
    N --- D
    N --- C
    H -.->|"SSH 127.0.0.1:2222 para 22"| U
    C <-->|"DNS / LDAP / Kerberos / SMB / RPC"| S
    S -.->|"Encaminhamento DNS"| I
```

O container utiliza a rede `host` do Ubuntu, portanto os serviços do Samba são acessíveis pelo IP da própria VM, sem um endereço separado de bridge Docker. O DNS do domínio resolve nomes internos e encaminha consultas externas. Os volumes persistentes armazenam configurações, banco de dados e cache, independentemente da recriação do container.

O cliente Windows usa o DNS do controlador para localizar o Active Directory. O servidor emite tickets Kerberos, disponibiliza LDAP e compartilhamentos SYSVOL/NETLOGON, e centraliza contas e políticas de grupo. A rede NAT do VirtualBox separa o laboratório da rede física; o SSH é encaminhado apenas no loopback do hospedeiro.

## Configuração do ambiente

### Máquinas virtuais e ferramentas

| Característica | DC1 — Samba Server | CLIENTE01 — Windows |
| --- | --- | --- |
| Sistema | Ubuntu Server 24.04.5 LTS | Windows 11 Pro |
| RAM | 3.072 MB | 6.144 MB |
| Processadores | 4 vCPUs | 4 vCPUs |
| Disco virtual | 25 GB | 80 GB |
| Adaptador | Intel PRO/1000 MT Desktop | Intel PRO/1000 MT Desktop |
| Rede / cabo virtual | Rede NAT SambaLab / conectado | Rede NAT SambaLab / conectado |
| Ferramentas | Bash, Docker, Samba, DNS, Kerberos, SSH | Windows PowerShell 5.1, RSAT, GPMC |

Versões registradas nas evidências da etapa 02: Docker Engine `29.10.2`, Docker Compose `v5.8.1`, Samba `4.19.5-Ubuntu`, imagem base `ubuntu:24.04`. Essas versões descrevem o laboratório; a receita com tag de versão da distribuição pode receber atualizações de pacotes em novas construções. O Windows utiliza EFI, TPM 2.0 e Secure Boot conforme a configuração registrada.

### Rede e identidade do domínio

| Parâmetro | Valor |
| --- | --- |
| Rede virtual | `SambaLab` — NAT Network |
| Prefixo / máscara | `10.55.0.0/24` / `255.255.255.0` |
| DHCP | Desabilitado na configuração definitiva |
| Gateway | `10.55.0.1` |
| Interface do servidor | `enp0s3` |
| IP do DC | `10.55.0.10/24` |
| IP do Windows | `10.55.0.20/24` |
| Hostname / FQDN do DC | `dc1` / `dc1.lab.test` |
| Hostname / FQDN do cliente | `CLIENTE01` / `CLIENTE01.lab.test` |
| Domínio DNS e floresta | `lab.test` |
| Realm Kerberos | `LAB.TEST` |
| Nome NetBIOS | `LAB` |
| DN base | `DC=lab,DC=test` |
| DNS efetivo do Ubuntu e Windows | `10.55.0.10` |
| DNS inicial do Ubuntu | `1.1.1.1`, `8.8.8.8` (antes do AD) |
| Encaminhador DNS do Samba | `1.1.1.1` |
| Acesso SSH | TCP `127.0.0.1:2222` → `10.55.0.10:22` |

> O Netplan da etapa 01 conserva os DNS iniciais. A etapa 03 configura o resolvedor efetivo do Ubuntu para consultar exclusivamente o Samba. Não configure um DNS público como alternativo no cliente do domínio.

### Container e armazenamento persistente

| Parâmetro | Valor |
| --- | --- |
| Projeto Compose | `samba-lab` |
| Imagem local | `samba-lab-ad-dc:2.0` |
| Container | `samba-dc` |
| Backend DNS | `SAMBA_INTERNAL` |
| Rede | `host` |
| Privilégios | `privileged: true` (laboratório dedicado) |
| Reinicialização | `unless-stopped` |

| Volume lógico | Volume Docker | Destino |
| --- | --- | --- |
| `samba_etc` | `samba-lab_samba_etc` | `/etc/samba` |
| `samba_data` | `samba-lab_samba_data` | `/var/lib/samba` |
| `samba_cache` | `samba-lab_samba_cache` | `/var/cache/samba` |
| Bind mount de backups | `docker/backups/` | `/backups` |

### Serviços e portas

| Serviço | Porta / transporte | Função |
| --- | --- | --- |
| SSH | 22/TCP (2222/TCP no hospedeiro) | Administração do Ubuntu |
| DNS | 53/TCP e UDP | Resolução e descoberta do domínio |
| Kerberos | 88/TCP e UDP | Autenticação por tickets |
| RPC Endpoint Mapper | 135/TCP | Descoberta de endpoints RPC |
| LDAP | 389/TCP e UDP | Consulta ao diretório e descoberta do DC |
| SMB | 445/TCP | SYSVOL, NETLOGON e operações de domínio |
| Kpasswd | 464/TCP e UDP | Alteração de senhas Kerberos |
| LDAPS / catálogo global | 636/TCP, 3268–3269/TCP | Serviços de diretório quando disponíveis |
| RPC dinâmico | Faixa configurada no servidor | Operações administrativas do AD |

A tabela descreve serviços relevantes, não uma lista exaustiva de regras de firewall nem uma afirmação de que todas as portas foram testadas. O script do Windows verifica TCP 53, 88, 135, 389, 445 e 464. As portas de AD não devem ser redirecionadas para a rede física.

### Registros DNS

| Tipo | Nome | Resposta / destino |
| --- | --- | --- |
| A | `dc1.lab.test` | `10.55.0.10` |
| A | `intranet.lab.test` | `10.55.0.10` |
| PTR | `10.0.55.10.in-addr.arpa` | `dc1.lab.test.` |
| SRV | `_ldap._tcp.lab.test` | `dc1.lab.test:389` |
| SRV | `_ldap._tcp.dc._msdcs.lab.test` | `dc1.lab.test:389` |
| SRV | `_kerberos._tcp.lab.test` | `dc1.lab.test:88` |
| SRV | `_kerberos._udp.lab.test` | `dc1.lab.test:88` |
| SRV | `_kpasswd._tcp.lab.test` | `dc1.lab.test:464` |

Zona reversa: `0.55.10.in-addr.arpa`, registro `10`. O nome `intranet` é um exemplo de resolução DNS, não a implantação de um servidor web.

## Contas e organização do domínio

### Contas administrativas

| Ambiente | Login | Finalidade |
| --- | --- | --- |
| Ubuntu | `labadmin` | Conta local com sudo e SSH |
| Windows | `.\adminlocal` | Administrador local de CLIENTE01 |
| Active Directory | `LAB\Administrator` | Administrador do domínio |

### Funcionários fictícios

| Unidade organizacional (OU) | Grupo de segurança global | Nome | Login no Windows |
| --- | --- | --- | --- |
| TI | `GG_TI` | Joao Silva | `LAB\joao.ti` |
| TI | `GG_TI` | Maria Souza | `LAB\maria.ti` |
| Administrativo | `GG_ADMINISTRATIVO` | Pedro Santos | `LAB\pedro.adm` |
| Administrativo | `GG_ADMINISTRATIVO` | Ana Costa | `LAB\ana.adm` |
| Financeiro | `GG_FINANCEIRO` | Carlos Lima | `LAB\carlos.fin` |
| Financeiro | `GG_FINANCEIRO` | Julia Oliveira | `LAB\julia.fin` |

O formato alternativo para autenticação é `usuario@lab.test` no Windows e `usuario@LAB.TEST` nos exemplos Kerberos. As OUs organizam os objetos e definem o escopo das políticas; grupos de segurança representam associações para autorização, sem conceder automaticamente privilégios de administrador ou permissões sobre arquivos.

**Credenciais:** as senhas do laboratório são fornecidas separadamente pelo grupo ao professor, por canal privado. Em uma instalação nova, defina senhas exclusivas e fortes; o provisionamento e o cadastro solicitam os valores interativamente. Não grave senhas no README, nos CSVs, no Compose ou nos comandos de apresentação.

## Estrutura do repositório

```text
samba-dc-docker/
├── infraestrutura/     # Netplan, hosts, preparação e validação
├── docker/              # Dockerfile, compose.yaml, entrypoint e instalação
├── servicos/            # DNS, Kerberos e verificações
├── administracao/       # CSVs, criação, inventário e validação do AD
├── cliente/             # Validação PowerShell do Windows
├── manutencao/          # Backup, recuperação e testes integrados
├── seguranca/           # GPOs, reversão, validação e assets/
├── documentacao/
│   ├── guias/           # Sete guias de instalação (PDF e DOCX)
│   └── relatorios/      # Sete relatórios técnicos (PDF e DOCX)
├── apresentacao/
│   ├── slides/
│   └── roteiros/
├── .gitignore
└── README.md
```

Cada módulo técnico inclui `evidencias/` com capturas e resultados e `tests/` com verificações. Os arquivos de orientação e commits são materiais individuais de apoio; o README central reúne as instruções comuns.

## Roteiro de instalação

Os passos abaixo são para **uma instalação nova**. Os guias individuais contêm a sequência completa e as capturas. Não execute novamente provisionamento, alterações de rede ou recriação de contas em um domínio já funcional. Comandos `bash` são executados no Ubuntu (como `labadmin`, com sudo quando indicado); comandos PowerShell são executados no hospedeiro ou na VM Windows conforme a indicação.

### 01 — Infraestrutura Linux

1. Instale o VirtualBox e obtenha as ISOs oficiais do Ubuntu Server 24.04 LTS e Windows 11 Pro. Habilite virtualização no equipamento físico.
2. Crie a Rede NAT SambaLab com prefixo `10.55.0.0/24`. Para instalação inicial, use DHCP temporário ou NAT convencional conforme necessário; depois fixe os IPs e desabilite DHCP na SambaLab.
3. Crie DC1 com os recursos da tabela e instale o Ubuntu Server, criando `labadmin` e habilitando OpenSSH Server. No console, confira a interface e a rota antes de alterar a rede.
4. Configure hostname, `/etc/hosts`, IP e gateway usando os modelos [hosts.example](infraestrutura/hosts.example) e [netplan.yaml](infraestrutura/netplan.yaml). Faça cópias dos arquivos originais; evite duas definições concorrentes para a mesma interface.
5. No console local da VM, confira permissões do YAML (`600`) e valide com `sudo netplan generate` e `sudo netplan try`. Confirme apenas se a conexão funcionar. Se o cloud-init recriar a configuração, siga o guia da etapa 01.
6. Configure a regra de SSH na Rede NAT (TCP loopback `127.0.0.1`, porta 2222 → IP `10.55.0.10`, porta 22).

Exemplo de Netplan inicial (arquivo real no repositório):

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [10.55.0.10/24]
      routes:
        - to: default
          via: 10.55.0.1
      nameservers:
        addresses: [1.1.1.1, 8.8.8.8]
```

Entrada a preservar/adicionar em `/etc/hosts`:

```text
10.55.0.10 dc1.lab.test dc1
```

No PowerShell do hospedeiro, a partir do repositório clonado:

```powershell
ssh -p 2222 labadmin@127.0.0.1
```

Na primeira sessão Ubuntu, crie a pasta do projeto (`mkdir -p ~/samba-dc-docker`) e saia (`exit`). No hospedeiro:

```powershell
scp -P 2222 -r infraestrutura docker servicos administracao manutencao labadmin@127.0.0.1:/home/labadmin/samba-dc-docker/
ssh -p 2222 labadmin@127.0.0.1
```

No Ubuntu, ainda na instalação inicial:

```bash
cd ~/samba-dc-docker
sudo bash infraestrutura/preparar-servidor.sh
sudo hostnamectl set-hostname dc1
bash infraestrutura/validar-infraestrutura.sh
```

O preparador instala utilitários e prepara a infraestrutura; não deve ser executado sobre o controlador já implantado. Valide a rede, o horário e SSH, reinicie quando apropriado e crie o snapshot inicial no VirtualBox.

### 02 — Docker e Samba AD DC

Os arquivos [Dockerfile](docker/Dockerfile), [compose.yaml](docker/compose.yaml) e [entrypoint.sh](docker/entrypoint.sh) descrevem a imagem personalizada, o serviço e os modos `provision` e `serve`. O provisionamento cria o domínio uma única vez; a inicialização cotidiana verifica os arquivos persistentes e inicia o Samba em primeiro plano.

```bash
cd ~/samba-dc-docker/docker
sudo bash instalar-docker.sh
sudo ss -lntup '( sport = :53 )'
```

Se o listener stub do `systemd-resolved` ocupar a porta 53 na instalação inicial, libere-o conforme o guia. O procedimento a seguir pressupõe que o serviço esteja ativo com a configuração padrão e que `/etc/resolv.conf` tenha sido preservado:

```bash
sudo mkdir -p /etc/systemd/resolved.conf.d
printf '[Resolve]\nDNSStubListener=no\n' | sudo tee /etc/systemd/resolved.conf.d/samba-lab.conf
sudo ln -sfn /run/systemd/resolve/resolv.conf /etc/resolv.conf
sudo systemctl restart systemd-resolved
sudo ss -lntup '( sport = :53 )'
getent ahostsv4 ubuntu.com
```

Identifique outros serviços concorrentes antes de modificá-los. Não aplique esse ajuste depois da configuração definitiva da etapa 03.

```bash
mkdir -p backups evidencias
chmod 700 backups
sudo docker compose config -q
sudo docker compose build
sudo docker compose run --rm samba-dc provision
sudo docker compose up -d
sudo docker compose ps
sudo docker exec samba-dc samba-tool domain info 10.55.0.10
bash validar-samba.sh
```

O modo `provision` solicita e confirma uma senha de Administrator de pelo menos 12 caracteres. O pacote `samba-ad-provision` fornece arquivos de schema necessários ao AD. O arquivo `.env.example` é opcional e contém apenas o encaminhador DNS. Em caso de estado parcial ou falha de schema, investigue os logs e preserve os dados antes de tentar novamente.

### 03 — DNS e Kerberos

```bash
cd ~/samba-dc-docker/servicos
sudo apt update
sudo apt install -y krb5-user dnsutils
dig @10.55.0.10 ubuntu.com A +short
```

Somente após confirmar que o DNS Samba responde internamente e externamente, preserve o resolvedor anterior e instale a configuração definitiva. Não sobrescreva um backup preexistente.

```bash
sudo mkdir -m 700 /root/etapa03-dns
sudo cp -a /etc/resolv.conf /root/etapa03-dns/
sudo install -m 644 resolv.conf.example /etc/resolv.conf.etapa03
sudo mv -T /etc/resolv.conf.etapa03 /etc/resolv.conf
sudo systemctl disable --now systemd-resolved
cat /etc/resolv.conf
```

Conteúdo de [resolv.conf.example](servicos/resolv.conf.example):

```text
search lab.test
nameserver 10.55.0.10
```

Consulte os registros existentes antes de criar. Execute apenas os comandos de criação dos objetos ausentes:

```bash
dig @10.55.0.10 intranet.lab.test A +short
dig @10.55.0.10 0.55.10.in-addr.arpa SOA +short
dig @10.55.0.10 -x 10.55.0.10 +short
sudo docker exec -it samba-dc samba-tool dns add 10.55.0.10 lab.test intranet A 10.55.0.10 -U Administrator
sudo docker exec -it samba-dc samba-tool dns zonecreate 10.55.0.10 0.55.10.in-addr.arpa -U Administrator
sudo docker exec -it samba-dc samba-tool dns add 10.55.0.10 0.55.10.in-addr.arpa 10 PTR dc1.lab.test. -U Administrator
```

Configure o cliente Kerberos com [krb5.conf](servicos/krb5.conf), que usa `default_realm = LAB.TEST`, `dns_lookup_kdc = true`, `rdns = false` e mapeia `lab.test` para `LAB.TEST`.

```bash
sudo cp -a /etc/krb5.conf /root/etapa03-dns/krb5.conf.original
sudo install -m 644 krb5.conf /etc/krb5.conf
bash testar-servicos.sh
bash testar-kerberos.sh Administrator@LAB.TEST
```

O validador Kerberos solicita o TGT e o ticket CIFS e limpa seu próprio cache temporário. A obtenção de um ticket de serviço não é, por si só, prova de autorização sobre arquivos. Caso o resolvedor deixe de funcionar, siga a reversão do guia da etapa 03, preservando a configuração da porta 53 e o estado anterior do serviço.

### 04 — Administração do Active Directory

O módulo utiliza [setores.csv](administracao/setores.csv) e [usuarios.csv](administracao/usuarios.csv) para definir OUs, grupos e funcionários. As senhas não fazem parte dos CSVs.

```bash
cd ~/samba-dc-docker/administracao
cat setores.csv usuarios.csv
sudo docker exec samba-dc samba-tool domain passwordsettings show
bash criar-estrutura.sh
bash criar-usuarios.sh
bash listar-ad.sh
bash validar-ad.sh
bash ../servicos/testar-kerberos.sh joao.ti@LAB.TEST
```

O cadastro é interativo e preserva contas existentes. Os scripts verificam a localização esperada dos objetos e evitam duplicação. A validação verifica 24 itens (OUs, grupos, contas, associações e estado habilitado). Para consultar a conta `joao.ti`, por exemplo:

```bash
sudo docker exec samba-dc samba-tool user show joao.ti --attributes=distinguishedName,sAMAccountName,userPrincipalName,memberOf,userAccountControl
```

Operações administrativas disponíveis em uma conta de teste, somente quando necessário: `samba-tool user disable`, `user enable` e `user setpassword`. Não altere senhas nem desabilite contas durante a apresentação.

### 05 — Integração do Windows ao domínio

Crie a VM Windows 11 Pro com os recursos indicados. Utilize NAT convencional temporário se necessário para instalar o sistema. Crie a conta local `adminlocal`, instale Guest Additions e, com a VM desligada, associe seu adaptador à Rede NAT SambaLab com cabo conectado. Configure IPv4 estático nas propriedades do adaptador (`ncpa.cpl`), usando `10.55.0.20`, máscara `255.255.255.0`, gateway `10.55.0.1` e DNS exclusivo `10.55.0.10`.

No VirtualBox, crie uma pasta compartilhada temporária e somente leitura chamada `Etapa05`, apontando para a raiz do repositório que contém `cliente/`. No Windows, em PowerShell elevado como `.\adminlocal`:

```powershell
New-Item -ItemType Directory -Force C:\SambaLab
Copy-Item '\\VBOXSVR\Etapa05\cliente' C:\SambaLab -Recurse
cd C:\SambaLab\cliente
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\testar-dominio.ps1 -Mode PreJoin
```

O modo PreJoin prevê 13 verificações. Corrija falhas antes de ingressar no domínio. Se o computador ainda não se chama CLIENTE01:

```powershell
Add-Computer -DomainName 'lab.test' -NewName 'CLIENTE01' -Credential (Get-Credential 'LAB\Administrator') -Restart
```

Se já possuir o nome correto, omita `-NewName 'CLIENTE01'`. Alternativamente, use `sysdm.cpl` → Computer Name → Change → Domain e informe `lab.test`. Utilize apenas um método.

Após reiniciar, entre como `.\adminlocal`, abra PowerShell elevado e valide:

```powershell
Test-ComputerSecureChannel
cd C:\SambaLab\cliente
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\testar-dominio.ps1 -Mode Machine
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0
```

No login `LAB\Administrator`, execute `dsa.msc` para administrar usuários e computadores. No login comum `LAB\joao.ti`, abra PowerShell sem elevação:

```powershell
whoami
$env:LOGONSERVER
klist
cd C:\SambaLab\cliente
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\testar-dominio.ps1 -Mode User -ExpectedUser joao.ti
```

Remova a pasta compartilhada temporária do VirtualBox quando terminar a transferência. Mantenha os scripts legíveis pelos funcionários e protegidos contra alterações não autorizadas.

### 06 — Backup, persistência e recuperação

A manutenção usa duas estratégias independentes: backup online do AD e backup frio dos volumes Docker. A cópia fria preserva ACLs, atributos estendidos e proprietários numéricos e requer uma breve indisponibilidade do DC. Faça backups apenas em armazenamento privado, com espaço livre suficiente.

```bash
cd ~/samba-dc-docker/manutencao
free -h
df -h /
bash validar-servidor.sh
sudo bash backup-online.sh
```

Para o backup frio, encerre sessões do Windows e agende uma janela de manutenção. O script para e tenta reiniciar o DC, inclusive em caso de falha:

```bash
sudo bash backup.sh
sudo docker ps
sudo ls -1 /var/backups/samba-lab/
```

Substitua `NOME_DO_BACKUP` pelo diretório real gerado pelo script:

```bash
BUNDLE='/var/backups/samba-lab/NOME_DO_BACKUP'
sudo bash -c 'cd "$1" && sha256sum -c SHA256SUMS' _ "$BUNDLE"
set -o pipefail
sudo bash testar-restauracao.sh "$BUNDLE" 2>&1 | tee evidencias/restauracao.txt
```

O teste restaura a cópia fria em volumes temporários independentes, sem rede e sem iniciar outro controlador. A verificação offline não equivale a um exercício completo de recuperação de desastre em um segundo DC ativo; o backup nativo tem procedimento de recuperação próprio.

Para testar a recriação do container, após backup verificado e em janela de manutenção:

```bash
cd ~/samba-dc-docker/docker
sudo docker compose down
sudo docker compose up -d --no-build
sudo docker compose ps
cd ../manutencao
set -o pipefail
bash validar-servidor.sh 2>&1 | tee evidencias/integrado-pos-recriacao.txt
bash ../servicos/testar-kerberos.sh joao.ti@LAB.TEST
```

Confirme novamente Machine e User no Windows. Nunca use `docker compose down -v` em um domínio funcional: a opção remove volumes nomeados definidos no Compose. Preserve os backups e a imagem Docker identificada no backup frio.

### 07 — GPO e segurança do domínio

No Windows, como administrador local, instale a ferramenta de políticas:

```powershell
Add-WindowsCapability -Online -Name Rsat.GroupPolicy.Management.Tools~~~~0.0.1.0
Get-WindowsCapability -Online -Name Rsat.GroupPolicy.Management.Tools~~~~0.0.1.0
```

Crie uma pasta compartilhada temporária `Etapa07`, somente leitura, apontando para a raiz que contém `seguranca/`. Copie os arquivos:

```powershell
Copy-Item '\\VBOXSVR\Etapa07\seguranca' C:\SambaLab -Recurse
```

Entre como `LAB\Administrator`, abra PowerShell elevado nessa conta e execute:

```powershell
Import-Module GroupPolicy
Get-GPO -All -Domain lab.test -Server dc1.lab.test
cd C:\SambaLab\seguranca
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\configurar-gpo.ps1
```

Abra `gpmc.msc` e confira as políticas de usuário, os vínculos habilitados e o filtro `Authenticated Users`. O módulo publica a imagem corporativa no NETLOGON. A configuração manual equivalente está no guia da etapa 07.

| Política | OU vinculada | Configuração |
| --- | --- | --- |
| `GPO_FINANCEIRO_RESTRICOES` | Financeiro | `NoControlPanel` = 1 (DWORD), restrição da interface de configurações |
| `GPO_ADMINISTRATIVO_WALLPAPER` | Administrativo | `Wallpaper` = caminho UNC e `WallpaperStyle` = `2` (Stretch) |
| Sem as duas novas GPOs | TI | Perfil de controle |

Caminho da imagem: `\\dc1.lab.test\NETLOGON\sambalab-wallpaper.jpg`.

Em cada sessão comum, execute `gpupdate /target:user /force`, encerre e inicie a sessão novamente e consulte `gpresult /scope user /r`. Execute o validador correspondente à conta (ver demonstração abaixo). Em caso de necessidade de reversão, use `desativar-gpo.ps1` como administrador do domínio e atualize a sessão dos usuários; o script desabilita os vínculos, sem excluir as políticas. Não altere a Default Domain Policy.

Após alterações de GPO, atualize os backups e as exportações com os procedimentos da etapa 06.

## Resultados e evidências

Os números abaixo correspondem aos registros de execução e às capturas do projeto. As verificações das diferentes etapas têm escopos distintos e algumas se sobrepõem; por isso não são somadas como um único índice de qualidade.

| Etapa | Resultado registrado | Evidências e registros |
| :---: | --- | --- |
| 01 | 8/8 verificações, zero falhas antes e após reboot | [Resultados](infraestrutura/evidencias/resultados.md) · [Validação](infraestrutura/evidencias/13-validacao-infraestrutura.png) |
| 02 | 12/12 em três execuções (inicial, restart, reboot), zero falhas | [Resultados](docker/evidencias/resultados.md) · [DC ativo](docker/evidencias/05-controlador-dominio.png) |
| 03 | 12/12 verificações DNS/horário, zero falhas nos registros; TGT e CIFS emitidos | [Resultados](servicos/evidencias/resultados.md) · [Validação](servicos/evidencias/04-validacao-servicos.png) |
| 04 | 3 OUs, 3 grupos, 6 funcionários; 24/24 antes e após reboot | [Resultados](administracao/evidencias/resultados.md) · [Validação](administracao/evidencias/05-validacao-ad.png) |
| 05 | Machine 16/16 e User 5/5; canal seguro `True` | [Resultados](cliente/evidencias/resultados.md) · [Machine](cliente/evidencias/06b-validacao-computador.png) · [User](cliente/evidencias/06a-validacao-usuario.png) |
| 06 | Dois backups nativos e dois frios; SHA-256 OK; 3.866 objetos verificados na restauração, zero erros; 6 blocos integrados sem falhas | [Resultados](manutencao/evidencias/resultados.md) · [Recuperação](manutencao/evidencias/04-teste-restauracao.png) |
| 07 | TI 4/4, Financeiro 4/4, Administrativo 6/6; total 14/14 | [Resultados](seguranca/evidencias/resultados.md) · [GPMC](seguranca/evidencias/01-politicas-grupo.png) |

### Infraestrutura e cabeamento virtual

Ambos os adaptadores estão habilitados, conectados à mesma Rede NAT SambaLab e com cabo virtual conectado. A regra SSH está restrita ao hospedeiro.

| Servidor | Cliente Windows |
| --- | --- |
| ![Adaptador e cabo do servidor](infraestrutura/evidencias/03-servidor-adaptador-rede.png) | ![Adaptador e cabo do cliente](infraestrutura/evidencias/04-cliente-adaptador-rede.png) |

[Configuração da Rede NAT](infraestrutura/evidencias/05-rede-nat-sambalab.png) · [Redirecionamento SSH](infraestrutura/evidencias/06-redirecionamento-ssh.png) · [Netplan e rota](infraestrutura/evidencias/10-configuracao-rede.png)

### Controlador em execução e volumes

![Samba AD DC e domínio lab.test](docker/evidencias/05-controlador-dominio.png)

[Imagem Docker](docker/evidencias/01-docker-imagem.png) · [Container ativo](docker/evidencias/03-container-execucao.png) · [Volumes](docker/evidencias/04-volumes-persistentes.png)

### Resolução DNS e autenticação

![Registros DNS do Active Directory](servicos/evidencias/02-registros-srv.png)

[DNS interno e externo](servicos/evidencias/01-resolucao-dns.png) · [Tickets Kerberos](servicos/evidencias/03-autenticacao-kerberos.png)

### Administração e integração Windows

![Administração gráfica do domínio](cliente/evidencias/04-administracao-rsat.png)

[Unidades organizacionais](administracao/evidencias/01-unidades-organizacionais.png) · [Grupos e membros](administracao/evidencias/03-grupos-membros.png) · [Windows no domínio](cliente/evidencias/02-windows-dominio.png) · [Login de funcionário](cliente/evidencias/05-autenticacao-usuario.png)

### Backup e recuperação

![Validação de recuperação offline](manutencao/evidencias/04-teste-restauracao.png)

Os registros apresentam 3.866 objetos verificados no banco recuperado e 3.860 no banco ativo em outra execução, ambos sem erros. São observações de momentos distintos, não uma medida de perda de dados. O monitoramento registrou CPU de 0,01%, memória de 290,5 MiB (9,70%), 59 PIDs e 35% de utilização da raiz, valores pontuais, não médias de desempenho.

[Backups](manutencao/evidencias/02-backups-realizados.png) · [SHA-256](manutencao/evidencias/03-integridade-sha256.png) · [Validação integrada](manutencao/evidencias/05-validacao-integrada.png) · [Snapshots](manutencao/evidencias/06-snapshots.png)

### Políticas de grupo

| Financeiro | Administrativo | TI |
| --- | --- | --- |
| ![Bloqueio do painel](seguranca/evidencias/02-restricao-financeiro.png) | ![Wallpaper corporativo](seguranca/evidencias/03-wallpaper-administrativo.png) | ![Painel disponível](seguranca/evidencias/04-ti-sem-restricoes.png) |
| Painel de Controle bloqueado | Papel de parede imposto | Sem as novas restrições |

A consulta de política de senhas registrou complexidade ativa, comprimento mínimo de 7 caracteres, histórico de 24 senhas, idade mínima de 1 dia e máxima de 42 dias; limite de tentativas igual a 0 (bloqueio automático por tentativas desativado). Não foram alterados esses parâmetros na etapa 07. [Evidência](seguranca/evidencias/06-politicas-senhas.png).

## Dificuldades e soluções

| Etapa | Dificuldade / ponto de atenção | Correção ou procedimento adotado |
| --- | --- | --- |
| 01 | Perda de comunicação com o gateway na transição para IP fixo. | Revisão da rede virtual, endereçamento e rota padrão. A configuração final registra `10.55.0.1` como gateway e conectividade restabelecida. |
| 01/02 | Limitação de recursos durante a construção da imagem. | Revisão dos recursos da VM; a configuração documentada ao final foi 3 GB de RAM e 4 vCPUs. |
| 02 | Conflito com listener DNS do Ubuntu na porta 53. | Desabilitação do stub do systemd-resolved e ajuste do resolvedor conforme a etapa de instalação. |
| 02 | Falha no provisionamento por ausência dos arquivos de schema do AD. | Inclusão explícita de `samba-ad-provision` no Dockerfile, reconstrução da imagem e novo provisionamento no ambiente inicial, após preservar o estado parcial. |
| 02 | Persistência de arquivos de um provisionamento incompleto. | Separação dos modos provision e serve e verificação dos arquivos persistentes; prevenção de novo provisionamento sobre domínio existente. |
| 03 | Encaminhamento externo e resolução pelo DNS padrão falharam após reinicialização. | Consolidação do resolvedor com DNS do Samba e nova validação das consultas; registros posteriores apresentam zero falhas. |
| 04 | Necessidade de manter contas e grupos consistentes entre execuções. | CSVs, funções compartilhadas, verificação de objetos existentes e validação de associações. |
| 05 | Instalação e ingresso exigem etapas distintas de rede e identidade. | NAT temporário para instalar o Windows, DNS exclusivo do DC, conta local separada e validação antes/depois do ingresso. |
| 06 | Backup consistente sem sobrescrever o domínio em produção. | Cópia fria com parada controlada, verificação SHA-256 e restauração em volumes temporários isolados. |
| 07 | Papel de parede não atualizou inicialmente. | Conferência de gpresult, acesso ao JPEG, valores de política e atualização da sessão. A captura final demonstra a imagem aplicada. |

Os procedimentos detalhados de diagnóstico e recuperação encontram-se nos guias. Em falhas de rede, não reprovisione o domínio. Em falhas de GPO, confira OU, filtro, vínculo, SYSVOL, NETLOGON e horário antes de modificar políticas.

## Demonstração prática

A demonstração utiliza o ambiente pronto. Inicie primeiro o DC1, confirme o Samba ativo e depois inicie CLIENTE01. Não execute instalação, alteração de senhas, backup frio, restauração de snapshots ou reprovisionamento durante a apresentação. As capturas registram os procedimentos que exigem interrupção.

### Mikael — Infraestrutura (Ubuntu)

No VirtualBox, mostre as VMs, os dois adaptadores, cabo conectado, rede NAT e regra SSH. No PowerShell físico, conecte com `ssh -p 2222 labadmin@127.0.0.1`. No Ubuntu:

```bash
hostname -f
ip -br a
ip route
timedatectl
cd ~/samba-dc-docker
bash infraestrutura/validar-infraestrutura.sh
```

### Kauan — Docker e Samba (Ubuntu)

```bash
cd ~/samba-dc-docker/docker
sudo docker --version
sudo docker compose version
sudo docker image ls samba-lab-ad-dc
sudo docker compose ps
sudo docker exec samba-dc samba -V
sudo docker inspect -f '{{range .Mounts}}{{println .Name "->" .Destination}}{{end}}' samba-dc
sudo docker exec samba-dc samba-tool domain info 10.55.0.10
bash validar-samba.sh
```

Explique Dockerfile, Compose, schema, provisionamento separado da inicialização e volumes nomeados.

### Ariel — DNS e Kerberos (Ubuntu)

```bash
cd ~/samba-dc-docker/servicos
cat /etc/resolv.conf
dig +short dc1.lab.test A
dig +short intranet.lab.test A
dig +short -x 10.55.0.10
dig +short SRV _ldap._tcp.dc._msdcs.lab.test
dig +short SRV _kerberos._tcp.lab.test
dig +short ubuntu.com A
bash testar-servicos.sh
bash testar-kerberos.sh joao.ti@LAB.TEST
```

Informe a credencial de forma interativa e explique TGT, ticket de serviço e descoberta pelo DNS.

### Hugo — Administração do AD (Ubuntu)

```bash
cd ~/samba-dc-docker/administracao
bash listar-ad.sh
sudo docker exec samba-dc samba-tool ou list
sudo docker exec samba-dc samba-tool group listmembers GG_TI
sudo docker exec samba-dc samba-tool user show joao.ti --attributes=distinguishedName,sAMAccountName,memberOf
bash validar-ad.sh
```

Mostre os três setores e os CSVs; explique que associação a grupo não significa concessão automática de permissões de arquivos.

### Gabriel — Integração Windows

Como `.\adminlocal`, PowerShell elevado:

```powershell
ipconfig /all
nltest /dsgetdc:lab.test
Test-ComputerSecureChannel
cd C:\SambaLab\cliente
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\testar-dominio.ps1 -Mode Machine
```

Mostre `sysdm.cpl` e, como `LAB\Administrator`, `dsa.msc`. Entre depois como `LAB\joao.ti`, sem elevação:

```powershell
whoami
$env:USERDNSDOMAIN
$env:LOGONSERVER
klist
Get-ChildItem '\\dc1.lab.test\NETLOGON'
cd C:\SambaLab\cliente
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\testar-dominio.ps1 -Mode User -ExpectedUser joao.ti
```

### Pascon — GPO e segurança (Windows)

Mostre os vínculos em `gpmc.msc` na conta administrativa. Em cada login comum, execute `whoami` e `gpresult /scope user /r` e o comando correspondente abaixo:

```powershell
cd C:\SambaLab\seguranca
# Na sessão LAB\carlos.fin:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\validar-gpo.ps1 -ExpectedUser carlos.fin
# Na sessão LAB\pedro.adm:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\validar-gpo.ps1 -ExpectedUser pedro.adm
# Na sessão LAB\joao.ti:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\validar-gpo.ps1 -ExpectedUser joao.ti
```

Abra `control.exe` no Financeiro (bloqueado) e TI (disponível). Mostre o wallpaper do Administrativo. Execute somente o comando correspondente à sessão corrente.

### Jefferson — Manutenção e conclusão (Ubuntu)

```bash
cd ~/samba-dc-docker/manutencao
sudo docker stats --no-stream samba-dc
sudo ls -1 /var/backups/samba-lab/
# Defina BUNDLE com o caminho real do backup existente.
BUNDLE='/var/backups/samba-lab/NOME_DO_BACKUP'
sudo bash -c 'cd "$1" && sha256sum -c SHA256SUMS' _ "$BUNDLE"
bash validar-servidor.sh
```

Mostre as evidências de backup, recuperação, snapshots e exportações, sem interromper o domínio. Conclua destacando a recuperação offline, a persistência e o funcionamento integrado dos serviços.

## Documentação técnica

Os guias descrevem como reproduzir a instalação; os relatórios registram o desenvolvimento, fundamentação, resultados e dificuldades. Os PDFs são destinados à leitura, e os DOCX permitem edição.

| Etapa | Guia PDF | Guia DOCX | Relatório PDF | Relatório DOCX |
| --- | --- | --- | --- | --- |
| 01 — Infraestrutura Linux | [PDF](documentacao/guias/Guia_Etapa_01_Infraestrutura_Linux.pdf) | [Word](documentacao/guias/Guia_Etapa_01_Infraestrutura_Linux.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_01_Infraestrutura_Linux.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_01_Infraestrutura_Linux.docx) |
| 02 — Docker e Samba AD DC | [PDF](documentacao/guias/Guia_Etapa_02_Docker_Samba_AD_DC.pdf) | [Word](documentacao/guias/Guia_Etapa_02_Docker_Samba_AD_DC.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_02_Docker_Samba_AD_DC.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_02_Docker_Samba_AD_DC.docx) |
| 03 — DNS e Kerberos | [PDF](documentacao/guias/Guia_Etapa_03_DNS_Kerberos.pdf) | [Word](documentacao/guias/Guia_Etapa_03_DNS_Kerberos.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_03_DNS_Kerberos.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_03_DNS_Kerberos.docx) |
| 04 — Administração do AD | [PDF](documentacao/guias/Guia_Etapa_04_Administracao_Active_Directory.pdf) | [Word](documentacao/guias/Guia_Etapa_04_Administracao_Active_Directory.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_04_Administracao_Active_Directory.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_04_Administracao_Active_Directory.docx) |
| 05 — Integração Windows | [PDF](documentacao/guias/Guia_Etapa_05_Integracao_Windows.pdf) | [Word](documentacao/guias/Guia_Etapa_05_Integracao_Windows.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_05_Integracao_Windows.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_05_Integracao_Windows.docx) |
| 06 — Backup e persistência | [PDF](documentacao/guias/Guia_Etapa_06_Backup_Persistencia_Recuperacao.pdf) | [Word](documentacao/guias/Guia_Etapa_06_Backup_Persistencia_Recuperacao.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_06_Backup_Persistencia_Recuperacao.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_06_Backup_Persistencia_Recuperacao.docx) |
| 07 — GPO e segurança | [PDF](documentacao/guias/Guia_Etapa_07_GPO_Seguranca_Dominio.pdf) | [Word](documentacao/guias/Guia_Etapa_07_GPO_Seguranca_Dominio.docx) | [PDF](documentacao/relatorios/Relatorio_Etapa_07_GPO_Seguranca_Dominio.pdf) | [Word](documentacao/relatorios/Relatorio_Etapa_07_GPO_Seguranca_Dominio.docx) |

Materiais da apresentação: [slides](apresentacao/slides/) e [roteiros](apresentacao/roteiros/). Esses diretórios recebem os arquivos da apresentação final.

## Vídeos individuais

Cada integrante deverá disponibilizar um vídeo de até **dois minutos**, explicando sua participação, os arquivos desenvolvidos e os resultados da etapa. Substitua os textos da última coluna pelos links definitivos dos vídeos e, se desejado, registre os mesmos endereços nos arquivos `video.md` das etapas.

| Etapa | Integrante | Registro individual | Link do vídeo |
| --- | --- | --- | --- |
| 01 | Mikael | [video.md](infraestrutura/evidencias/video.md) | A inserir |
| 02 | Kauan | [video.md](docker/evidencias/video.md) | A inserir |
| 03 | Ariel | [video.md](servicos/evidencias/video.md) | A inserir |
| 04 | Hugo | [video.md](administracao/evidencias/video.md) | A inserir |
| 05 | Gabriel | [video.md](cliente/evidencias/video.md) | A inserir |
| 06 | Jefferson | [video.md](manutencao/evidencias/video.md) | A inserir |
| 07 | Pascon | [video.md](seguranca/evidencias/video.md) | A inserir |

## Máquinas virtuais

As exportações OVA permitem transportar o laboratório para outro computador com VirtualBox. Os tamanhos abaixo correspondem aos arquivos registrados nas evidências; novas exportações podem apresentar valores diferentes.

| Máquina | Formato | Tamanho registrado | Link privado |
| --- | --- | --- | --- |
| DC1 — Samba Server | OVA | 2,35 GB | https://drive.google.com/drive/folders/1UiE7lxs5OZmZG_WbjA2b2eLtd4-bOG1B?usp=sharing |
| CLIENTE01 — Windows | OVA - 7-zip - 01 | 28,5 GB | https://drive.google.com/drive/folders/16O8c7QQXTrPo7Z4PGFPOPyIWzidKWyQ3?usp=drive_link |
| CLIENTE01 — Windows | OVA - 7-zip - 02, 03, 04 | 28,5 GB | https://drive.google.com/drive/folders/1mXMoAD61MC_SQtLIrMPdDtgT2KMSsMrk?usp=sharing |
| A VM Windows foi compactada via 7-zip, Baixe os arquivos 01, 02, 03 e 04 para ter o arquivo OVA completo |

[Evidência das exportações](manutencao/evidencias/07-exportacoes-vms.png). Os links devem conceder acesso apenas aos integrantes e ao professor, porque as VMs contêm contas, dados de autenticação e configurações do domínio. Não disponibilize os discos publicamente. Utilize uma instalação Windows devidamente licenciada para a finalidade pretendida.

Para importar o laboratório: configure a Rede NAT SambaLab com o prefixo original e DHCP desabilitado; importe as OVAs no VirtualBox; confira adaptadores, cabo conectado e redirecionamento SSH; ligue DC1, aguarde os serviços e depois ligue CLIENTE01. Não execute simultaneamente duas cópias do mesmo controlador na mesma rede. Confirme IP, DNS, horário, canal seguro e validação integrada. Preserve snapshots coordenados das duas máquinas, preferencialmente com desligamento correto.

## Segurança e manutenção

- Este é um laboratório acadêmico isolado com um único DC. O uso de `privileged: true` e rede `host` facilita o ambiente experimental, mas reduz o isolamento e não é uma recomendação de arquitetura de produção.
- Não publique senhas, arquivos `.env` com segredos, caches Kerberos, keytabs, bancos `.ldb`/`.tdb`, backups, discos de VMs ou certificados privados. O `.gitignore` é preventivo e não remove informações já rastreadas.
- Mantenha o encaminhamento SSH restrito a `127.0.0.1`; não exponha as portas AD na rede pública. Não desabilite indiscriminadamente firewall ou IPv6.
- Faça backups privados separados do servidor e proteja-os contra acesso indevido. A verificação SHA-256 detecta divergência em relação ao manifesto, mas não prova autenticidade contra adulteração de ambos os arquivos.
- Preserve os volumes persistentes; nunca utilize `docker compose down -v` ou limpeza indiscriminada de volumes em ambiente ativo.
- A restrição do Painel de Controle é uma política de interface, não substitui autorização de arquivos, controle de privilégios ou proteção contra execução maliciosa.
- A arquitetura não oferece redundância de DC nem alta disponibilidade. Para produção, seriam necessários revisão de privilégios do container, atualização de pacotes, política de senhas e bloqueio adequada, monitoramento contínuo, backups externos e exercícios completos de recuperação.

## Contribuições no GitHub

O repositório reúne a implementação das sete etapas. Cada integrante deve realizar commits correspondentes à própria contribuição, utilizando sua conta GitHub. A integração é organizada pelo responsável por meio de Pull Requests.

| Etapa | Branch sugerida |
| --- | --- |
| 01 | `feat/infraestrutura` |
| 02 | `feat/docker-samba` |
| 03 | `feat/dns-kerberos` |
| 04 | `feat/administracao-ad` |
| 05 | `feat/cliente-windows` |
| 06 | `feat/backup-testes` |
| 07 | `feat/gpo-seguranca` |

Fluxo de trabalho (exemplo para a etapa 02, em uma cópia limpa do repositório):

```bash
git switch main
git pull --ff-only origin main
git switch -c feat/docker-samba
# Copiar os arquivos revisados da pasta docker/.
git add -- docker/instalar-docker.sh
git commit -m "feat: automatiza instalacao do Docker"
# Adicionar os demais arquivos da própria etapa em commits específicos.
git status
git push -u origin feat/docker-samba
```

Revise os arquivos incluídos em cada commit, principalmente configurações, imagens e registros. Abra um Pull Request para `main`. Os guias, relatórios e slides são organizados nos diretórios de documentação e apresentação. Caso os vídeos sejam hospedados externamente, inclua seus links, com permissões de acesso compatíveis com a avaliação.

## Conclusão

A implementação demonstrou que um controlador Samba AD DC pode fornecer serviços de domínio em uma infraestrutura virtualizada com Docker, atendendo a um cliente Windows e permitindo a administração centralizada de usuários, grupos e políticas. Os registros documentam resolução DNS, autenticação Kerberos, integração do computador ao domínio, preservação de dados, recuperação offline e aplicação seletiva de GPOs. A organização modular e os guias permitem estudar e reproduzir o ambiente, enquanto os testes e evidências apoiam a demonstração acadêmica. O projeto é uma base de aprendizado em administração de servidores e não uma solução pronta para produção.

## Referências

Documentações técnicas e materiais de consulta utilizados nos módulos e nos guias:

- **ORACLE.** [Oracle VirtualBox — Networking details](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/networkingdetails.html). Rede NAT, interfaces e encaminhamento de portas.
- **CANONICAL.** [Ubuntu Server — Networking](https://ubuntu.com/server/docs/configuring-networks/). Configuração de rede Linux.
- **NETPLAN.** [Netplan CLI](https://netplan.readthedocs.io/en/stable/cli/) e [netplan try](https://netplan.readthedocs.io/en/0.106/netplan-try/). Validação das configurações de rede.
- **DOCKER.** [Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/) e [Compose plugin](https://docs.docker.com/compose/install/linux/).
- **DOCKER.** [Host network driver](https://docs.docker.com/engine/network/drivers/host/), [Volumes](https://docs.docker.com/engine/storage/volumes/) e [docker compose down](https://docs.docker.com/reference/cli/docker/compose/down/).
- **CANONICAL.** [Provision a Samba Active Directory Domain Controller](https://ubuntu.com/server/docs/how-to/samba/provision-samba-ad-controller/).
- **SAMBA TEAM.** [samba-tool — Manual da versão 4.19](https://www.samba.org/samba/samba/docs/4.19/man-html/samba-tool.8.html). Provisionamento, DNS, usuários, grupos, GPO e backup.
- **MIT.** [Kerberos — krb5.conf](https://web.mit.edu/kerberos/www/krb5-1.21/doc/admin/conf_files/krb5_conf.html) e [kvno](https://web.mit.edu/kerberos/www/krb5-1.21/doc/user/user_commands/kvno.html). Configuração e obtenção de tickets de serviço.
- **MICROSOFT.** [Add-Computer](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/add-computer) e [Test-ComputerSecureChannel](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/test-computersecurechannel). Ingresso e canal seguro.
- **MICROSOFT.** [Remote Server Administration Tools (RSAT)](https://learn.microsoft.com/en-us/troubleshoot/windows-server/system-management-components/remote-server-administration-tools).
- **MICROSOFT.** [Group Policy Management Console](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/manage/group-policy/group-policy-management-console), [New-GPLink](https://learn.microsoft.com/powershell/module/grouppolicy/new-gplink) e [Set-GPRegistryValue](https://learn.microsoft.com/powershell/module/grouppolicy/set-gpregistryvalue).
- **MICROSOFT.** [Políticas do Painel de Controle](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-controlpanel), [Configuração de plano de fundo](https://learn.microsoft.com/windows/configuration/background/) e [gpresult](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/gpresult).
- **GNU PROJECT.** [GNU tar Manual](https://www.gnu.org/software/tar/manual/). Arquivamento e preservação de atributos.
- **GNU PROJECT.** [SHA-2 utilities](https://www.gnu.org/software/coreutils/manual/html_node/sha2-utilities.html). Verificação de integridade.
- **GITHUB.** [GitHub flow](https://docs.github.com/en/get-started/using-github/github-flow) e [Ignoring files](https://docs.github.com/en/get-started/git-basics/ignoring-files).

---

Grupo 1 — Samba-DC em container | IFS Campus Itabaiana | Ciência da Computação | 2026.
