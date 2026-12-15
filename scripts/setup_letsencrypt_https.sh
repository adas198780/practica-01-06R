#!/bin/bash

# Mostramos los comandos y paramos si hay un error
set -ex

export DEBIAN_FRONTEND=noninteractive

# Carpeta donde está este script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Cargamos las variables del .env
source "$SCRIPT_DIR/.env"

# Desactivamos el sitio SSL autofirmado de la práctica 1.4 y borramos el VirtualHost SSL anterior
a2dissite default-ssl.conf || true
a2dissite 000-default-le-ssl.conf || true
rm -f /etc/apache2/sites-available/000-default-le-ssl.conf
systemctl reload apache2

# Instalamos Certbot con snap
snap install core || true
snap refresh core || true
apt remove -y certbot || true
snap install --classic certbot || true
ln -fs /snap/bin/certbot /usr/bin/certbot

# Obtenemos (o reutilizamos) el certificado y configuramos Apache con redirección a HTTPS
certbot --apache -m "$LE_EMAIL" --agree-tos --no-eff-email -d "$LE_DOMAIN" --non-interactive --redirect --reinstall
