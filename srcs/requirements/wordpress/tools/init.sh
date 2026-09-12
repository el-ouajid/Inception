#!/bin/bash

echo "WordPress container starting..."

mkdir -p /run/php
mkdir -p /var/www/html

cd /var/www/html

if [ ! -f wp-config.php ]; then

    echo "Installing WordPress files..."

    wget https://wordpress.org/latest.tar.gz
    tar -xzf latest.tar.gz --strip-components=1
    rm latest.tar.gz

    echo "Waiting for MariaDB..."

    until mariadb -h mariadb \
        -u"$MYSQL_USER" \
        -p"$MYSQL_PASSWORD" \
        "$MYSQL_DATABASE" \
        -e "SELECT 1;" >/dev/null 2>&1
    do
        sleep 2
    done

    echo "MariaDB is ready."

    echo "Creating wp-config.php..."

    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$MYSQL_PASSWORD" \
        --dbhost="mariadb:3306" \
        --allow-root

    echo "Installing WordPress..."

    wp core install \
        --url="https://mel-ouaj.42.fr" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root

    echo "Creating additional WordPress user..."

    wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root

    chown -R www-data:www-data /var/www/html
    
    echo "WordPress installation complete."
    
else

    echo "WordPress already installed. Skipping installation."

    chown -R www-data:www-data /var/www/html

fi

echo "Starting PHP-FPM..."

exec php-fpm8.2 -F
