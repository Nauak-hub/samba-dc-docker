#!/usr/bin/env bash
# Backup nativo do Samba; a senha e solicitada pelo samba-tool.
set -euo pipefail
[[ $EUID == 0 ]] || { echo 'Execute com sudo.' >&2; exit 1; }
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../docker"
[[ $(docker inspect -f '{{.State.Running}}' samba-dc) == true ]]
install -d -m 700 backups
name="online-$(date -u +%Y%m%dT%H%M%SZ)-$$"
docker exec samba-dc mkdir -m 700 "/backups/$name"
docker exec -it samba-dc samba-tool domain backup online --server=dc1.lab.test --targetdir="/backups/$name" -U Administrator
# O diretorio e protegido; nao publicar o arquivo.
archive=$(find "backups/$name" -maxdepth 1 -type f -name 'samba-backup*' -size +0c -print -quit)
[[ -n $archive ]]
printf 'Backup nativo: %s\n' "$archive"
