#!/usr/bin/env bash
# Simula apenas a saida da CLI para testar o validador, sem Docker real.
set -euo pipefail
BASE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/sudo" <<'MOCK'
#!/usr/bin/env bash
[[ $1 == -v ]] && exit 0
shift 4 # docker exec samba-dc samba-tool
case "$1 $2" in
 'domain info') echo 'Domain : lab.test';;
 'ou list') printf '%s\n' OU=TI,DC=lab,DC=test OU=Administrativo,DC=lab,DC=test OU=Financeiro,DC=lab,DC=test;;
 'group show') case "$3" in GG_TI) setor=TI;; GG_ADMINISTRATIVO) setor=Administrativo;; GG_FINANCEIRO) setor=Financeiro;; esac; echo "dn: CN=$3,OU=$setor,DC=lab,DC=test";;
 'group listmembers') case "$3" in GG_TI) printf '%s\n' joao.ti; [[ ${SIM_FALHA:-0} == 1 ]] || echo maria.ti;; GG_ADMINISTRATIVO) printf '%s\n' pedro.adm ana.adm;; GG_FINANCEIRO) printf '%s\n' carlos.fin julia.fin;; esac;;
 'user show') case "$3" in *.ti) setor=TI;; *.adm) setor=Administrativo;; *.fin) setor=Financeiro;; esac; echo "dn: CN=$3,OU=$setor,DC=lab,DC=test"; echo 'userAccountControl: 512';;
 *) exit 1;;
esac
MOCK
chmod +x "$TMP/sudo"
export PATH="$TMP:$PATH"
saida=$(bash "$BASE/validar-ad.sh")
grep -Fxq 'Falhas: 0' <<< "$saida"
echo 'Cenario completo: aprovado (24 verificacoes).'
if saida=$(SIM_FALHA=1 bash "$BASE/validar-ad.sh"); then
    echo 'Erro: falha esperada nao detectada.' >&2; exit 1
fi
grep -Fxq 'Falhas: 1' <<< "$saida"
echo 'Cenario com membro ausente: falha detectada.'
