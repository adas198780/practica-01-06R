#!/bin/bash

# Mostramos los comandos y paramos si hay un error
set -ex

export DEBIAN_FRONTEND=noninteractive

# Carpeta donde está este script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Cargamos las variables del .env
source "$SCRIPT_DIR/.env"

# Herramientas y módulos PHP que necesita WordPress
apt install -y curl unzip php-curl php-gd php-mbstring php-xml php-zip

# Descargamos la última versión de WordPress y la descomprimimos en /tmp
rm -rf /tmp/wordpress /tmp/latest.tar.gz
curl -o /tmp/latest.tar.gz https://wordpress.org/latest.tar.gz
tar -xzf /tmp/latest.tar.gz -C /tmp

# Vaciamos /var/www/html y movemos WordPress al directorio raíz
find /var/www/html -mindepth 1 -delete
mv /tmp/wordpress/* /var/www/html/

# Creamos la base de datos y el usuario
mysql -u root <<SQL
DROP DATABASE IF EXISTS $WP_DB_NAME;
CREATE DATABASE $WP_DB_NAME CHARACTER SET utf8mb4;
DROP USER IF EXISTS '$WP_DB_USER'@'$WP_DB_USER_HOST';
CREATE USER '$WP_DB_USER'@'$WP_DB_USER_HOST' IDENTIFIED BY '$WP_DB_PASSWORD';
GRANT ALL PRIVILEGES ON $WP_DB_NAME.* TO '$WP_DB_USER'@'$WP_DB_USER_HOST';
FLUSH PRIVILEGES;
SQL

# Copiamos wp-config-sample.php a wp-config.php y ponemos los datos del .env
CFG=/var/www/html/wp-config.php
cp /var/www/html/wp-config-sample.php $CFG
sed -i "s/database_name_here/$WP_DB_NAME/" $CFG
sed -i "s/username_here/$WP_DB_USER/" $CFG
sed -i "s/password_here/$WP_DB_PASSWORD/" $CFG
sed -i "s/localhost/$WP_DB_HOST/" $CFG

# Borramos las claves de seguridad por defecto y ponemos otras nuevas
sed -i "/AUTH_KEY/d;/SECURE_AUTH_KEY/d;/LOGGED_IN_KEY/d;/NONCE_KEY/d;/AUTH_SALT/d;/SECURE_AUTH_SALT/d;/LOGGED_IN_SALT/d;/NONCE_SALT/d" $CFG
curl -s https://api.wordpress.org/secret-key/1.1/salt/ | sed 's/\//_/g' > /tmp/wp-keys.txt
sed -i "/^define( 'DB_COLLATE'/r /tmp/wp-keys.txt" $CFG

# Copiamos el .htaccess para los enlaces permanentes
cp "$SCRIPT_DIR/../htaccess/.htaccess" /var/www/html/.htaccess

# Propietario www-data y reinicio de Apache
chown -R www-data:www-data /var/www/html
a2enmod rewrite
systemctl restart apache2
