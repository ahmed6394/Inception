#!/bin/bash
set -e

: "${DOMAIN_NAME:=gahmed.42.fr}"

SSL_DIR="/etc/nginx/ssl"
CRT="${SSL_DIR}/nginx.crt"
KEY="${SSL_DIR}/nginx.key"

mkdir -p "${SSL_DIR}"

if [ ! -f "${CRT}" ] || [ ! -f "${KEY}" ]; then
    echo "Generating self-signed TLS certificate for ${DOMAIN_NAME}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -subj "/C=DE/ST=BW/L=Heilbronn/O=42HN/OU=Inception/CN=${DOMAIN_NAME}" \
        -keyout "${KEY}" \
        -out "${CRT}"
    chmod 600 "${KEY}"
fi

exec nginx -g "daemon off;"