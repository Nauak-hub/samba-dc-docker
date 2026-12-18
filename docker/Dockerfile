# Imagem do controlador de dominio construida com pacotes do Ubuntu.
FROM ubuntu:24.04

# Evita iniciar daemons durante a instalacao dos pacotes na imagem.
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod +x /usr/sbin/policy-rc.d \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        samba-ad-dc \
        samba-ad-provision \
        samba-vfs-modules \
        samba-dsdb-modules \
        krb5-user \
        bind9-dnsutils \
        smbclient \
        iproute2 \
        ca-certificates \
    && rm -f /usr/sbin/policy-rc.d /etc/samba/smb.conf \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/samba-entrypoint

RUN chmod 755 /usr/local/bin/samba-entrypoint

ENTRYPOINT ["/usr/local/bin/samba-entrypoint"]

CMD ["serve"]
