#!/usr/bin/env bash
# Inventario sem expor atributos sensiveis ou senhas.
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/comum.sh"
preflight
echo '=== Unidades organizacionais ==='
ad ou list --full-dn
echo '=== Usuarios ==='
ad user list
while IFS=';' read -r setor grupo; do
    [[ $setor == setor || -z $setor ]] && continue
    echo "=== Membros de $grupo ==="
    ad group listmembers "$grupo"
done < "$BASE/setores.csv"
