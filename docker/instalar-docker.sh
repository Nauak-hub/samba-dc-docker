#!/usr/bin/env bash
# Instala Docker Engine e Compose pelo repositorio oficial, no HOST Ubuntu.
set -euo pipefail
if [[ $EUID -ne 0 ]]; then echo 'Execute com sudo.' >&2; exit 1; fi
. /etc/os-release
if [[ "$ID" != ubuntu || "$VERSION_ID" != 24.04 ]]; then
  echo 'Este script foi preparado para Ubuntu 24.04 LTS.' >&2; exit 1
fi
# Nao remove automaticamente pacotes de uma instalacao anterior.
for pkg in docker.io docker-compose docker-compose-v2 podman-docker containerd runc; do
  if [[ $(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null || true) == 'install ok installed' ]]; then
    echo "Pacote conflitante: $pkg. Revise antes de continuar." >&2; exit 1
  fi
done
apt-get update
apt-get install -y ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
cat > /etc/apt/sources.list.d/docker.sources <<SOURCES
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
SOURCES
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
docker --version
docker compose version
docker run --rm hello-world
