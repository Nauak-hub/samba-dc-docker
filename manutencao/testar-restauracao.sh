#!/usr/bin/env bash
# Restaura somente em volumes novos. Nenhum servico de rede e iniciado.
set -euo pipefail
[[ $EUID == 0 && $# == 1 ]] || { echo 'Uso: sudo bash testar-restauracao.sh /var/backups/samba-lab/backup-...'; exit 1; }
bundle=$(realpath -e -- "$1")
[[ $bundle == /var/backups/samba-lab/backup-* && -d $bundle ]]
(cd "$bundle"; sha256sum -c SHA256SUMS; tar -tzf volumes.tar.gz >/dev/null)
image=$(cat "$bundle/image-id.txt")
[[ $image =~ ^sha256:[a-f0-9]{64}$ ]]
docker image inspect "$image" >/dev/null
prefix="samba-lab-teste-$(date -u +%Y%m%dT%H%M%SZ)-$$"
vols=()
cleanup() { local rc=$?; trap - EXIT; for v in "${vols[@]}"; do docker volume rm "$v" >/dev/null || rc=1; done; exit "$rc"; }
trap cleanup EXIT
for part in etc data cache; do
  v="$prefix-$part"
  if docker volume inspect "$v" >/dev/null 2>&1; then echo 'Volume ja existe; abortando.' >&2; exit 1; fi
  docker volume create "$v" >/dev/null
  vols+=("$v")
done
docker run --rm --network none --privileged --hostname dc1 \
  --mount "type=volume,src=$prefix-etc,dst=/etc/samba,volume-nocopy" \
  --mount "type=volume,src=$prefix-data,dst=/var/lib/samba,volume-nocopy" \
  --mount "type=volume,src=$prefix-cache,dst=/var/cache/samba,volume-nocopy" \
  --mount "type=bind,src=$bundle,dst=/backup,readonly" --entrypoint bash "$image" -c '
  set -euo pipefail
  tar --acls --xattrs --xattrs-include="*" --numeric-owner -xzf /backup/volumes.tar.gz -C /
  test -s /etc/samba/smb.conf && test -s /var/lib/samba/private/sam.ldb && test -f /var/lib/samba/.lab-provisioned
  echo "[OK] Arquivos essenciais restaurados"
  samba-tool dbcheck --cross-ncs
  users=$(samba-tool user list)
  for u in Administrator joao.ti maria.ti pedro.adm ana.adm carlos.fin julia.fin; do grep -Fixq "$u" <<< "$users"; done
  for g in GG_TI GG_ADMINISTRATIVO GG_FINANCEIRO; do samba-tool group show "$g" >/dev/null; done
  samba-tool computer list | grep -Eix "CLIENTE01[$]?"
  echo "[OK] Usuarios, grupos e computador recuperados"
'
echo '[OK] Restauracao offline validada; volumes temporarios serao removidos.'
