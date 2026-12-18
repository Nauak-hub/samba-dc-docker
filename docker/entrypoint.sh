#!/usr/bin/env bash
# Separa o provisionamento (uma unica vez) da inicializacao cotidiana.
set -euo pipefail
CONF=/etc/samba/smb.conf
DB=/var/lib/samba/private/sam.ldb
MARKER=/var/lib/samba/.lab-provisioned
mkdir -p /run/samba /var/log/samba
case "${1:-serve}" in
  provision)
    if [[ -f "$MARKER" ]]; then
      echo 'Dominio ja provisionado; nao sera recriado.'
      exit 0
    fi
    if [[ -e "$CONF" || -e "$DB" ]]; then
      echo 'Estado parcial ou existente. Pare e investigue; nao apague volumes.' >&2
      exit 1
    fi
    # A senha nao entra no Compose, Git, historico do shell ou ambiente persistente.
    # O argumento adminpass ainda pode ser observado por processos privilegiados.
    read -rsp 'Senha de Administrator (forte, exclusiva do laboratorio): ' password
    echo
    read -rsp 'Confirme a senha: ' confirmation
    echo
    if [[ "$password" != "$confirmation" || ${#password} -lt 12 ]]; then
      echo 'As senhas devem coincidir e ter pelo menos 12 caracteres.' >&2
      exit 1
    fi
    samba-tool domain provision \
      --server-role=dc --use-rfc2307 --dns-backend=SAMBA_INTERNAL \
      --realm="$REALM" --domain="$DOMAIN" --host-ip="$DC_IP" \
      --adminpass="$password" \
      --option="dns forwarder=$DNS_FORWARDER" \
      --option="interfaces=lo $DC_IP/24" \
      --option='bind interfaces only=yes'
    unset password confirmation
    test -s "$CONF" && test -s "$DB" && touch "$MARKER"
    echo 'Provisionamento concluido.'
    ;;
  serve)
    if [[ ! -f "$MARKER" || ! -s "$CONF" || ! -s "$DB" ]]; then
      echo 'Dominio nao provisionado. Execute primeiro o modo provision.' >&2
      exit 1
    fi
    cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
    # Mantem o processo Samba em primeiro plano para o Docker supervisionar.
    exec samba --foreground --no-process-group
    ;;
  *)
    # Permite comandos administrativos avulsos na imagem.
    exec "$@"
    ;;
esac
