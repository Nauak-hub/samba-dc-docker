#!/usr/bin/env bash
# Valida respostas reais, nao apenas o codigo de saida do dig.
set -uo pipefail
DC=10.55.0.10
FQDN=dc1.lab.test
falhas=0
check() {
    local nome="$1"; shift
    if "$@"; then printf '[OK] %s\n' "$nome"; else
        printf '[FALHA] %s\n' "$nome"; falhas=$((falhas+1))
    fi
}
consulta() { dig +time=3 +tries=1 +short "$@"; }
a_dc() { consulta @"$DC" "$FQDN" A | grep -Fxq "$DC"; }
a_tcp() { consulta @"$DC" +tcp "$FQDN" A | grep -Fxq "$DC"; }
srv() { consulta @"$DC" "$1" SRV | grep -Eiq "^[0-9]+[[:space:]]+[0-9]+[[:space:]]+$2[[:space:]]+dc1\.lab\.test\.$"; }
externo() { consulta "$@" ubuntu.com A | grep -Eq '^[0-9]+(\.[0-9]+){3}$'; }
dns_padrao() { consulta _ldap._tcp.lab.test SRV | grep -Eiq '[[:space:]]389[[:space:]]+dc1\.lab\.test\.$'; }
registro() { consulta @"$DC" intranet.lab.test A | grep -Fxq "$DC"; }
reverso() { consulta @"$DC" -x "$DC" | grep -Fixq "$FQDN."; }
hora() { [[ $(timedatectl show -p NTPSynchronized --value) == yes ]]; }
resolver() { awk '$1=="nameserver"{print $2}' /etc/resolv.conf | grep -Fxq "$DC" && [[ $(awk '$1=="nameserver"{print $2}' /etc/resolv.conf | sort -u) == "$DC" ]]; }
echo '=== Validacao Etapa 03: DNS e horario ==='
check 'Registro A do DC' a_dc
check 'DNS via TCP' a_tcp
check 'LDAP SRV' srv _ldap._tcp.lab.test 389
check 'Kerberos SRV UDP' srv _kerberos._udp.lab.test 88
check 'Kerberos SRV TCP' srv _kerberos._tcp.lab.test 88
check 'Encaminhamento externo' externo @"$DC"
check 'DNS exclusivo do host' resolver
check 'Consulta SRV pelo DNS padrao' dns_padrao
check 'Resolucao externa pelo DNS padrao' externo
check 'Registro intranet' registro
check 'PTR do controlador' reverso
check 'Horario sincronizado' hora
printf 'Falhas: %d\n' "$falhas"
(( falhas == 0 ))
