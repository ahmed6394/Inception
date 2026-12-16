FROM debian:trixie

RUN apt-get update && apt-get upgrade -y && apt-get install -y \
    php-fpm \
    php-mysqli \
    php-zip \
    curl \
    ca-certificates \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

RUN mkdir -p /run/php /var/www/html

COPY tools/php.conf /etc/php/8.4/fpm/pool.d/www.conf
COPY tools/setup-wp.sh /usr/local/bin/setup-wp.sh

RUN chmod +x /usr/local/bin/setup-wp.sh && sed -i 's/\r$//' /usr/local/bin/setup-wp.sh

ENTRYPOINT ["/usr/local/bin/setup-wp.sh"]