#!/bin/bash
set -eu

: "${DB_NAME:?DB_NAME is required}"
: "${DB_USER:?DB_USER is required}"
: "${DB_ADMIN_USER:?DB_ADMIN_USER is required}"

read_secret() {
    local name="$1"
    local path="/run/secrets/${name}"
    if [ ! -f "${path}" ]; then
        echo "Missing secret: ${path}" >&2
        exit 1
    fi
    tr -d '\r\n' < "${path}"
}

sql_escape() {
    printf "%s" "$1" | sed "s/'/''/g"
}

DB_ROOT_PASSWORD="$(read_secret db_root_password)"
DB_USER_PASSWORD="$(read_secret db_password)"
DB_ADMIN_PASSWORD="$(read_secret db_admin_password)"

DB_ROOT_PASSWORD_SQL="$(sql_escape "${DB_ROOT_PASSWORD}")"
DB_USER_PASSWORD_SQL="$(sql_escape "${DB_USER_PASSWORD}")"
DB_ADMIN_PASSWORD_SQL="$(sql_escape "${DB_ADMIN_PASSWORD}")"

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB database..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null

    mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
    pid="$!"

    until mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot ping --silent >/dev/null 2>&1; do
        sleep 1
    done

    mariadb --socket=/run/mysqld/mysqld.sock -uroot <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_USER_PASSWORD}';
CREATE USER IF NOT EXISTS '${DB_ADMIN_USER}'@'%' IDENTIFIED BY '${DB_ADMIN_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'%';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_ADMIN_USER}'@'%';
FLUSH PRIVILEGES;
SQL

    MYSQL_PWD="${DB_ROOT_PASSWORD}" mariadb-admin --socket=/run/mysqld/mysqld.sock -uroot shutdown
    wait "${pid}" || true
    echo "Database initialized."
else
    echo "Database already initialized."
fi

echo "Starting MariaDB server..."
exec mariadbd --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0