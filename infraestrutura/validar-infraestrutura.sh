#!/usr/bin/env bash
# Diagnostico somente leitura. Executavel na etapa inicial e no ambiente final.
# Retorna 0 se todos os 8 testes passarem; 1 se qualquer requisito falhar.
set -uo pipefail
IP_ESPERADO='10.55.0.10/24'
GATEWAY='10.55.0.1'
FQDN='dc1.lab.test'
falhas=0
testes=0

verificar() {
    local descricao=$1; shift
    testes=$((testes + 1))
    if "$@"; then
        printf '[OK] %s\n' "$descricao"
    else
        printf '[FALHA] %s\n' "$descricao"
        falhas=$((falhas + 1))
    fi
}

# AWK consome toda a saida, evitando SIGPIPE com grep -q e pipefail.
checar_ip() {
    ip -o -4 addr show scope global | awk -v ip="$IP_ESPERADO" '$4 == ip {ok=1} END {exit !ok}'
}
checar_rota() {
    ip -4 route show default | awk -v gw="$GATEWAY" '{for(i=1;i<NF;i++) if($i=="via" && $(i+1)==gw) ok=1} END {exit !ok}'
}
checar_hostname() { [[ $(hostname -s) == dc1 && $(hostname -f) == "$FQDN" ]]; }
checar_hosts() {
    # Confere a entrada no arquivo e a resolucao efetiva pelo NSS.
    awk -v ip="${IP_ESPERADO%/*}" -v fqdn="$FQDN" '
        {sub(/#.*/, ""); if ($1==ip) for(i=2;i<=NF;i++) if($i==fqdn) ok=1}
        END {exit !ok}' /etc/hosts || return 1
    getent ahostsv4 "$FQDN" | awk -v ip="${IP_ESPERADO%/*}" '$1==ip {ok=1} END {exit !ok}'
}
checar_hora() { [[ $(timedatectl show -p NTPSynchronized --value) == yes ]]; }
checar_internet() { curl -fsS --connect-timeout 5 --max-time 15 -o /dev/null https://ubuntu.com/; }
checar_dns() { timeout 15 getent ahostsv4 ubuntu.com >/dev/null; }

printf '=== Validacao etapa 01 | %s ===\n' "$(date -Is)"
verificar 'IP estatico esperado' checar_ip
verificar 'Gateway esperado' checar_rota
verificar 'Hostname e FQDN' checar_hostname
verificar 'Resolucao local pelo hosts' checar_hosts
verificar 'Resolucao de nomes externos' checar_dns
verificar 'Acesso HTTPS externo' checar_internet
verificar 'Horario sincronizado por NTP' checar_hora
verificar 'Servico SSH ativo' systemctl is-active --quiet ssh
printf 'Testes: %s | Aprovados: %s\n' "$testes" "$((testes - falhas))"
printf 'Falhas: %s\n' "$falhas"
(( falhas == 0 ))
