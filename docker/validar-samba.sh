#!/usr/bin/env bash
# Validacao somente leitura. Executar no host; nao exibe credenciais.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
fail=0
check() {
  local label=$1; shift
  if "$@"; then printf '[OK] %s\n' "$label"; else
    printf '[FALHA] %s\n' "$label"; fail=$((fail+1)); fi
}
container_running() { [[ $(sudo docker inspect -f '{{.State.Running}}' samba-dc 2>/dev/null) == true ]]; }
domain_info() { local r; r=$(sudo docker exec samba-dc samba-tool domain info 10.55.0.10) || return 1; printf '%s\n' "$r"; grep -qi 'lab\.test' <<< "$r"; }
admin_exists() { sudo docker exec samba-dc samba-tool user list | grep -ix Administrator; }
role_ok() { sudo docker exec samba-dc testparm -s --parameter-name='server role' 2>/dev/null | grep -ix 'active directory domain controller'; }
a_record() { local r; r=$(dig @10.55.0.10 +time=3 +tries=1 +short dc1.lab.test A) || return 1; printf '%s\n' "$r"; [[ "$r" == 10.55.0.10 ]]; }
srv_record() { local r; r=$(dig @10.55.0.10 +time=3 +tries=1 +short _ldap._tcp.lab.test SRV) || return 1; printf '%s\n' "$r"; grep -Ei ' 389 dc1\.lab\.test\.$' <<< "$r"; }
forwarder() { local r; r=$(dig @10.55.0.10 +time=4 +tries=1 +short ubuntu.com A) || return 1; printf '%s\n' "$r"; grep -Eq '^[0-9]+(\.[0-9]+){3}$' <<< "$r"; }
volumes_ok() { local r; r=$(sudo docker inspect -f '{{range .Mounts}}{{println .Destination .Type}}{{end}}' samba-dc) || return 1; printf '%s\n' "$r"; for p in /etc/samba /var/lib/samba /var/cache/samba; do grep -Fxq "$p volume" <<< "$r" || return 1; done; }
echo '=== Validacao Etapa 02 ==='
check 'Docker Engine' sudo docker info --format '{{.ServerVersion}}'
check 'Docker Compose' sudo docker compose version
check 'Compose valido' sudo docker compose config -q
check 'Container em execucao' container_running
if container_running; then
  check 'Versao Samba' sudo docker exec samba-dc samba --version
  check 'Papel AD DC' role_ok
  check 'Dominio lab.test' domain_info
  check 'Conta Administrator' admin_exists
  check 'Registro A correto' a_record
  check 'Registro LDAP SRV' srv_record
  check 'Encaminhamento DNS' forwarder
  check 'Volumes persistentes montados' volumes_ok
else
  echo 'Testes do AD indisponiveis: container parado.'
fi
printf 'Falhas: %d\n' "$fail"
(( fail == 0 ))
