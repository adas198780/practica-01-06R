#!/bin/bash

# Mostramos los comandos y paramos si hay un error
set -ex

# Evitamos las pantallas interactivas durante las instalaciones
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

# Carpeta donde está este script (así las rutas funcionan desde cualquier sitio)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Actualizamos la lista de paquetes y el sistema
apt update
apt upgrade -y

# Instalamos el servidor web Apache
apt install apache2 -y

# Copiamos nuestro archivo de configuración de VirtualHost
cp "$SCRIPT_DIR/../conf/000-default.conf" /etc/apache2/sites-available

# Instalamos PHP y los módulos necesarios
apt install php libapache2-mod-php php-mysql -y

# Habilitamos el módulo rewrite de Apache
a2enmod rewrite

# Reiniciamos Apache para aplicar los cambios
systemctl restart apache2

# Instalamos MySQL Server
apt install mysql-server -y
