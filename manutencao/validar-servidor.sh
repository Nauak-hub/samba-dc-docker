#!/usr/bin/env bash
# Executa os validadores anteriores e verifica a integridade local do AD.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
fail=0
check() { local name=$1; shift; if "$@"; then echo "[OK] $name"; else echo "[FALHA] $name"; fail=$((fail+1)); fi; }
computer() { sudo docker exec samba-dc samba-tool computer list | grep -Eix 'CLIENTE01\$?'; }
check 'Docker e Samba' bash docker/validar-samba.sh
check 'DNS e horario' bash servicos/testar-servicos.sh
check 'Estrutura AD' bash administracao/validar-ad.sh
check 'Banco do AD (sem reparo)' sudo docker exec samba-dc samba-tool dbcheck --cross-ncs
check 'Conta do computador CLIENTE01' computer
check 'Consumo de recursos' sudo docker stats --no-stream samba-dc
printf 'Falhas nos blocos: %d\n' "$fail"
(( fail == 0 ))
