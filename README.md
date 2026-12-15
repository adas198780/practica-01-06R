# Práctica 1.6: instalación de WordPress en AWS (LAMP)

Se instala WordPress en una instancia EC2 de AWS con Ubuntu Server y la pila LAMP, de dos formas: en el directorio raíz (`/var/www/html`) y en un directorio propio (`/var/www/html/wordpress`). Todo se automatiza con scripts de Bash, y el sitio funciona por HTTPS con un certificado de Let's Encrypt.

Repositorio: https://github.com/adas198780/practica-01-06R

Sitio: https://adasdaw2026.duckdns.org

## Estructura del repositorio

```
.
├── README.md
├── conf/000-default.conf                      # VirtualHost con AllowOverride All
├── htaccess/.htaccess                         # reglas de enlaces permanentes de WordPress
├── images/                                    # capturas
└── scripts/
    ├── .env.example                           # variables sin valores
    ├── install_lamp.sh                        # instala Apache, PHP y MySQL
    ├── setup_letsencrypt_https.sh             # certificado Let's Encrypt y HTTPS
    ├── deploy_wordpress_root_directory.sh     # WordPress en /var/www/html
    └── deploy_wordpress_own_directory.sh      # WordPress en /var/www/html/wordpress
```

El archivo `.env` no se sube a GitHub (está en `.gitignore`). En el repositorio solo está `.env.example`.

## 1. Descargar el repositorio y crear el `.env`

La instancia EC2 es la misma de las prácticas anteriores (Ubuntu Server, IP elástica 3.83.18.213, puertos 22, 80 y 443 abiertos y dominio adasdaw2026.duckdns.org). Desde la consola del servidor (EC2 Instance Connect):

```bash
cd ~
git clone https://github.com/adas198780/practica-01-06R.git
cd ~/practica-01-06R/scripts
printf 'WP_DB_NAME=wordpress\nWP_DB_USER=wp_user\nWP_DB_PASSWORD=wp_pass_2026\nWP_DB_HOST=localhost\nWP_DB_USER_HOST=localhost\nWP_DIR=wordpress\nWP_HOME=https://adasdaw2026.duckdns.org\nWP_SITEURL=https://adasdaw2026.duckdns.org/wordpress\nLE_EMAIL=amik347@g.educaand.es\nLE_DOMAIN=adasdaw2026.duckdns.org\n' > .env
cat .env
```

El `.env` guarda los datos de la base de datos, las URLs de WordPress y los datos de Let's Encrypt.

![Archivo .env](images/01-env.png)

## 2. Instalar la pila LAMP

```bash
sudo bash install_lamp.sh
```

Instala Apache, PHP y MySQL, activa `mod_rewrite` y copia `conf/000-default.conf`, que tiene `AllowOverride All` para que funcione el `.htaccess` de WordPress.

![install_lamp.sh](images/02-install-lamp.png)

## 3. Certificado HTTPS con Let's Encrypt

```bash
sudo bash setup_letsencrypt_https.sh
```

El script desactiva el sitio SSL autofirmado de la práctica 1.4, instala Certbot con `snap` y ejecuta `certbot --apache` sin preguntas, con redirección de HTTP a HTTPS. Se reutiliza el certificado ya emitido para el dominio (`Certificate not yet due for renewal`) y se vuelve a instalar en el nuevo VirtualHost.

![Certbot](images/03-https.png)

## 4. WordPress en el directorio raíz

```bash
sudo bash deploy_wordpress_root_directory.sh
```

El script:

1. Descarga la última versión de WordPress en `/tmp` y la descomprime.
2. Mueve su contenido a `/var/www/html`.
3. Crea la base de datos y el usuario de MySQL con los valores del `.env`.
4. Copia `wp-config-sample.php` a `wp-config.php` y cambia con `sed` el nombre de la base de datos, el usuario, la contraseña y el host.
5. Borra las claves de seguridad por defecto y pone otras nuevas obtenidas de la API de WordPress.org (cambiando las `/` por `_` para que funcione `sed`).
6. Copia el `.htaccess`, pone como propietario a `www-data` y reinicia Apache.

![WordPress en el directorio raíz](images/04-wordpress-raiz.png)

## 5. WordPress en un directorio propio

```bash
sudo bash deploy_wordpress_own_directory.sh
```

Hace lo mismo que el anterior, pero WordPress queda en `/var/www/html/wordpress`. Además:

- Añade `WP_HOME` y `WP_SITEURL` a `wp-config.php`.
- Copia `index.php` a `/var/www/html` y lo apunta a `wordpress/wp-blog-header.php`.

![WordPress en el directorio propio](images/05-wordpress-directorio-propio.png)

## 6. Instalación de WordPress en el navegador

Se abre `https://adasdaw2026.duckdns.org/wordpress` y se rellena el formulario (título, usuario, contraseña y correo).

![Instalador de WordPress](images/06-instalador.png)

![WordPress instalado](images/07-exito.png)

Después se entra en el panel de administración:

![Panel de administración](images/08-panel.png)

## 7. Comprobación de wp-config.php

```bash
sudo tail -n 20 /var/www/html/wordpress/wp-config.php
```

![Final de wp-config.php](images/09-wp-config.png)
