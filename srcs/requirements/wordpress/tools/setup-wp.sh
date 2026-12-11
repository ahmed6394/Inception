#!/bin/bash
set -eu

: "${DB_NAME:?DB_NAME is required}"
: "${DB_USER:?DB_USER is required}"
: "${DB_HOST:?DB_HOST is required}"
: "${WP_URL:?WP_URL is required}"
: "${WP_TITLE:?WP_TITLE is required}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is required}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is required}"
: "${WP_USER:?WP_USER is required}"
: "${WP_EMAIL:?WP_EMAIL is required}"

read_secret() {
    local name="$1"
    local path="/run/secrets/${name}"
    if [ ! -f "${path}" ]; then
        echo "Missing secret: ${path}" >&2
        exit 1
    fi
    tr -d '\r\n' < "${path}"
}

DB_PASSWORD="$(read_secret db_password)"
WP_ADMIN_PASSWORD="$(read_secret wp_admin_password)"
WP_USER_PASSWORD="$(read_secret wp_user_password)"

mkdir -p /var/www/html
cd /var/www/html

echo "Waiting for MariaDB..."
until MYSQL_PWD="${DB_PASSWORD}" mariadb-admin ping -h"${DB_HOST}" -u"${DB_USER}" --silent >/dev/null 2>&1; do
    sleep 2
done

if [ ! -f "wp-config.php" ]; then
    echo "Setting up WordPress..."
    wp core download --allow-root --locale=en_US

    wp config create --allow-root \
        --dbname="${DB_NAME}" \
        --dbuser="${DB_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="${DB_HOST}:3306" \
        --skip-check

    wp core install --allow-root \
        --url="${WP_URL}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email

    if ! wp user get "${WP_USER}" --allow-root >/dev/null 2>&1; then
        wp user create "${WP_USER}" "${WP_EMAIL}" --user_pass="${WP_USER_PASSWORD}" --role=author --allow-root
    fi
else
    echo "WordPress already configured."
fi

chown -R www-data:www-data /var/www/html

echo "Starting php-fpm..."
exec php-fpm8.4 -F -R