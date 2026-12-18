#!/usr/bin/env bash
# Senhas solicitadas pelo proprio Samba; nao ficam em CSV ou argumentos.
# O terminal /dev/tty evita que a leitura de senhas consuma as linhas do CSV.
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/comum.sh"
preflight
while IFS=';' read -r usuario nome sobrenome setor grupo; do
    [[ $usuario == usuario ]] && continue
    [[ -n $usuario && -n $grupo ]] || continue
    if ! na_ou group "$grupo" "$setor"; then
        echo "[FALHA] Execute criar-estrutura.sh primeiro ($grupo)." >&2; exit 1
    fi
    usuarios=$(ad user list)
    if contem "$usuarios" "$usuario"; then
        echo "[EXISTE] $usuario (senha preservada)"
    else
        echo "Defina uma senha exclusiva para $usuario:"
        ad_interativo user create "$usuario" --given-name="$nome" \
            --surname="$sobrenome" --userou="OU=$setor" < /dev/tty
    fi
    if ! na_ou user "$usuario" "$setor"; then
        echo "[FALHA] Usuario $usuario fora da OU esperada." >&2; exit 1
    fi
    membros=$(ad group listmembers "$grupo")
    if contem "$membros" "$usuario"; then
        echo "[EXISTE] $usuario em $grupo"
    else
        ad group addmembers "$grupo" "$usuario"
    fi
done < "$BASE/usuarios.csv"
echo 'Cadastro concluido.'
