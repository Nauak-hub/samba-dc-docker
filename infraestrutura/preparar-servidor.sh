#!/usr/bin/env bash
# Instala ferramentas de infraestrutura em uma VM nova e dedicada.
# Nao executa provisionamento, nao altera rede/hostname e nao instala Samba.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo 'Execute: sudo bash infraestrutura/preparar-servidor.sh' >&2
    exit 1
fi
source /etc/os-release
if [[ ${ID:-} != ubuntu || ${VERSION_ID:-} != 24.04 ]]; then
    echo 'Este roteiro foi preparado para Ubuntu Server 24.04 LTS.' >&2
    exit 1
fi

# O controlador existente deve ser preservado: nao reinstalar pacotes de hora
# ou alterar servicos em um servidor ja configurado nas etapas posteriores.
if command -v docker >/dev/null 2>&1; then
    if ! containers=$(docker ps -a --format '{{.Names}}'); then
        echo 'Docker detectado, mas nao foi possivel consultar os containers. Revise manualmente.' >&2
        exit 1
    fi
    if grep -Fxq samba-dc <<< "$containers"; then
        echo 'Controlador existente detectado. Use apenas validar-infraestrutura.sh.' >&2
        exit 1
    fi
fi

# Requer DNS e conectividade externa funcionais durante a instalacao inicial.
apt-get update
apt-get install -y git curl ca-certificates nano dnsutils iputils-ping \
    iproute2 openssh-server systemd-timesyncd

# SSH sera acessivel pelo hospedeiro somente apos a regra NAT explicita.
systemctl enable --now ssh
systemctl enable --now systemd-timesyncd
timedatectl set-ntp true

echo 'Preparacao concluida. Configure hostname, hosts e rede pelo console da VM; depois valide.'
