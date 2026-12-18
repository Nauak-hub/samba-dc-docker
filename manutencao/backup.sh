#!/usr/bin/env bash
# Copia fria dos tres volumes, preservando ACLs, xattrs e donos numericos.
# Executar com sudo. Ha indisponibilidade temporaria do dominio.
set -euo pipefail
[[ $EUID == 0 ]] || { echo 'Execute com sudo.' >&2; exit 1; }
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../docker"
[[ $(docker inspect -f '{{.State.Running}}' samba-dc) == true ]] || { echo 'DC nao esta ativo.' >&2; exit 1; }
image=$(docker inspect -f '{{.Image}}' samba-dc)
for path in /etc/samba /var/lib/samba /var/cache/samba; do
  docker inspect -f '{{range .Mounts}}{{println .Destination .Type}}{{end}}' samba-dc | grep -Fx "$path volume" >/dev/null
done
umask 077
install -d -m 700 /var/backups/samba-lab
bundle=$(mktemp -d /var/backups/samba-lab/backup-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX)
printf '%s\n' "$image" > "$bundle/image-id.txt"
# Mesmo se o backup falhar, tentar religar o DC original.
recover() { local rc=$?; trap - EXIT; if ! docker compose start samba-dc; then echo 'ATENCAO: inicie o DC manualmente!' >&2; rc=1; fi; exit "$rc"; }
trap recover EXIT
docker compose stop -t 60 samba-dc
[[ $(docker inspect -f '{{.State.Running}}' samba-dc) == false ]]
[[ $(docker inspect -f '{{.State.ExitCode}}' samba-dc) != 137 ]] || { echo 'Parada forcada: backup frio cancelado.' >&2; exit 1; }
docker run --rm --network none --privileged --volumes-from samba-dc:ro \
  --mount "type=bind,src=$bundle,dst=/out" --entrypoint bash "$image" -c '
  set -euo pipefail; umask 077
  test -s /etc/samba/smb.conf && test -s /var/lib/samba/private/sam.ldb
  tar --acls --xattrs --xattrs-include="*" --numeric-owner -czf /out/volumes.tar.gz -C / etc/samba var/lib/samba var/cache/samba
'
(cd "$bundle"; tar -tzf volumes.tar.gz >/dev/null; sha256sum volumes.tar.gz image-id.txt > SHA256SUMS; sha256sum -c SHA256SUMS)
docker compose start samba-dc
trap - EXIT
printf 'Backup consistente criado: %s\n' "$bundle"
