#!/usr/bin/env bash
# Somente leitura. Confere existencia, localizacao, associacao e conta ativa.
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/comum.sh"
preflight
falhas=0
check() {
    local label=$1; shift
    if "$@"; then echo "[OK] $label"; else
        echo "[FALHA] $label"; falhas=$((falhas+1))
    fi
}
ativo() {
    local saida valor
    saida=$(ad user show "$1" --attributes=userAccountControl) || return 1
    valor=$(awk '/^userAccountControl: / {print $2; exit}' <<< "$saida")
    [[ $valor =~ ^[0-9]+$ ]] && (( (10#$valor & 2) == 0 ))
}
echo '=== Validacao Etapa 04: Active Directory ==='
ous=$(ad ou list --full-dn)
while IFS=';' read -r setor grupo; do
    [[ $setor == setor ]] && continue
    [[ -n $setor ]] || continue
    check "OU $setor" contem "$ous" "OU=$setor,$DN"
    check "Grupo $grupo na OU $setor" na_ou group "$grupo" "$setor"
done < "$BASE/setores.csv"
while IFS=';' read -r usuario nome sobrenome setor grupo; do
    [[ $usuario == usuario ]] && continue
    [[ -n $usuario ]] || continue
    check "Usuario $usuario na OU $setor" na_ou user "$usuario" "$setor"
    if membros=$(ad group listmembers "$grupo"); then
        check "Associacao $usuario -> $grupo" contem "$membros" "$usuario"
    else
        check "Associacao $usuario -> $grupo" false
    fi
    check "Conta $usuario habilitada" ativo "$usuario"
done < "$BASE/usuarios.csv"
echo "Falhas: $falhas"
(( falhas == 0 ))
