#!/usr/bin/env bash
# Testa o fluxo de sucesso/falha sem modificar rede, DNS ou /etc/hosts real.
# Requer Bash e utilitarios GNU (Ubuntu). Usa uma copia temporaria do validador.
set -euo pipefail
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/bin"
printf '127.0.0.1 localhost\n10.55.0.10 dc1.lab.test dc1\n' > "$tmp/hosts"
sed "s|/etc/hosts|$tmp/hosts|g" "$base/validar-infraestrutura.sh" > "$tmp/validador.sh"
cat > "$tmp/bin/mock" <<'MOCK'
#!/usr/bin/env bash
case "${0##*/}" in
 ip) case "$*" in
   '-o -4 addr show scope global') printf '2: enp0s3 inet 10.55.0.10/24 scope global\n';;
   '-4 route show default') printf 'default via 10.55.0.1 dev enp0s3\n';;
   *) exit 2;; esac;;
 hostname) case "$1" in -s) echo dc1;; -f) echo dc1.lab.test;; *) exit 2;; esac;;
 getent) case "$2" in dc1.lab.test) echo '10.55.0.10 STREAM dc1.lab.test';; ubuntu.com) [[ ${SIM_FALHA_DNS:-0} == 0 ]] || exit 2; echo '185.125.190.20 STREAM ubuntu.com';; *) exit 2;; esac;;
 timedatectl) echo yes;;
 curl|systemctl) exit 0;;
 *) exit 2;;
esac
MOCK
chmod +x "$tmp/bin/mock"
for cmd in ip hostname getent timedatectl curl systemctl; do ln -s mock "$tmp/bin/$cmd"; done
run() { PATH="$tmp/bin:$PATH" bash "$tmp/validador.sh"; }
saida=$(run)
grep -Fxq 'Testes: 8 | Aprovados: 8' <<< "$saida"
grep -Fxq 'Falhas: 0' <<< "$saida"
echo '[OK] Simulacao positiva: 8/8, codigo 0.'
if saida=$(SIM_FALHA_DNS=1 run); then echo 'Falha nao detectada'; exit 1; else codigo=$?; fi
[[ $codigo == 1 ]]
grep -Fxq '[FALHA] Resolucao de nomes externos' <<< "$saida"
grep -Fxq 'Falhas: 1' <<< "$saida"
echo '[OK] DNS externo indisponivel: 7/8, codigo 1.'
printf '127.0.0.1 localhost\n' > "$tmp/hosts"
if saida=$(run); then echo 'Entrada hosts ausente nao detectada'; exit 1; else codigo=$?; fi
[[ $codigo == 1 ]]
grep -Fxq '[FALHA] Resolucao local pelo hosts' <<< "$saida"
grep -Fxq 'Falhas: 1' <<< "$saida"
echo '[OK] Entrada hosts ausente: 7/8, codigo 1.'
