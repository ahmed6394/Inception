# Inception

This repository sets up a small Docker infrastructure with NGINX, WordPress (php-fpm), and MariaDB using Docker Compose.

## Layout
- `Makefile` - build/start/stop automation
- `secrets/` - local secret files (not committed)
- `srcs/docker-compose.yml` - stack definition
- `srcs/.env` - non-secret configuration
- `srcs/requirements/` - Dockerfiles and service config

## Setup
1. Add your domain to hosts (on the VM):
   - `127.0.0.1 gahmed.42.fr`
2. Create local secret files in `secrets/`:
   - `db_root_password.txt`
   - `db_password.txt`
   - `db_admin_password.txt`
   - `wp_admin_password.txt`
   - `wp_password.txt`
3. Create the local data directories (or let `make up` create them):
   - `/home/gahmed/data/mariadb`
   - `/home/gahmed/data/wordpress`

## Usage
- `make build`
- `make up`
- `make down`
- `make clean`
- `make restart`

## Notes
- NGINX is the only published entrypoint (`443`) and enforces TLSv1.2/TLSv1.3.
- WordPress and MariaDB data are stored in Docker named volumes mapped to `/home/gahmed/data/...`.
- Do not commit `.env` secrets or the contents of `secrets/`.