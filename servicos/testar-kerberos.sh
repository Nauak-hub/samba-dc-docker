#!/usr/bin/env bash
# Autenticacao real com cache temporario, sem guardar senha ou ticket.
set -euo pipefail
BASE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
export KRB5_CONFIG="$BASE/krb5.conf"
CACHE=$(mktemp -d)
chmod 700 "$CACHE"
export KRB5CCNAME="FILE:$CACHE/ticket"
cleanup() { kdestroy 2>/dev/null || true; rm -f -- "$CACHE/ticket"; rmdir -- "$CACHE"; }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
PRINCIPAL=${1:-Administrator@LAB.TEST}
echo '=== Validacao Kerberos ==='
echo 'Informe a senha do dominio quando solicitada (nao a senha do Ubuntu).'
kinit "$PRINCIPAL"
klist -s
klist
# Solicita ticket de servico CIFS, sem realizar acesso SMB.
kvno cifs/dc1.lab.test@LAB.TEST
klist
kdestroy
if klist -s; then echo '[FALHA] Cache ainda valido'; exit 1; fi
echo '[OK] TGT e ticket CIFS obtidos; cache destruido.'
echo 'Falhas: 0'
