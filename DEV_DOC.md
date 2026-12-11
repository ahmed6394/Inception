# Developer Documentation

## Overview
This project runs a 3-service Docker stack:
- `nginx` (HTTPS reverse proxy, only public entrypoint on port 443)
- `wordpress` (WordPress + PHP-FPM)
- `mariadb` (MariaDB database)

The stack is built with custom Dockerfiles and orchestrated with Docker Compose.

## Set up the environment from scratch
### Prerequisites
- Linux VM (recommended for evaluation)
- Docker Engine
- Docker Compose (v2, `docker compose`)
- `make`
- `openssl` (used inside the NGINX container/image runtime environment)

### Repository layout
- `Makefile` - build/run/cleanup commands
- `srcs/docker-compose.yml` - Compose stack definition
- `srcs/.env` - non-secret environment variables
- `srcs/requirements/nginx/` - NGINX Dockerfile, config, entrypoint
- `srcs/requirements/mariadb/` - MariaDB Dockerfile and init script
- `srcs/requirements/wordpress/` - WordPress/PHP-FPM Dockerfile, setup script, PHP config
- `secrets/` - local Docker secret files (not committed)

### Configuration files
#### `srcs/.env` (non-secret configuration)
This file contains non-sensitive values such as:
- `DOMAIN_NAME`, `WP_URL`
- `DB_NAME`, `DB_HOST`, `DB_USER`, `DB_ADMIN_USER`
- `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, `WP_EMAIL`

Passwords must not be stored in this file.

#### `srcs/docker-compose.yml`
This file defines:
- service builds and image names
- `env_file` usage
- Docker secrets
- the internal Docker network
- named volumes and mount points
- restart policies and MariaDB healthcheck

### Secrets
Create these local files in `secrets/` before starting the stack:

- `secrets/db_root_password.txt`
- `secrets/db_password.txt`
- `secrets/db_admin_password.txt`
- `secrets/wp_admin_password.txt`
- `secrets/wp_password.txt`

Notes:
- Each file should contain only the secret value.
- The files are ignored by Git (`.gitignore`) and must not be committed.
- Docker Compose mounts them into containers as Docker secrets under `/run/secrets/<name>`.

### Host setup
Add the local domain mapping on the VM (for this project):
```bash
127.0.0.1 gahmed.42.fr
```

## Build and launch the project
### Using the Makefile (recommended)
From the repository root:

```bash
make build
make up
```

Or simply:
```bash
make
```

`make up` will:
- create `/home/gahmed/data/mariadb` and `/home/gahmed/data/wordpress`
- run `docker compose -f srcs/docker-compose.yml up -d --build`

### Using Docker Compose directly
```bash
mkdir -p /home/gahmed/data/mariadb /home/gahmed/data/wordpress
docker compose -f srcs/docker-compose.yml build
docker compose -f srcs/docker-compose.yml up -d
```

## Manage containers and volumes
### Container commands
```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f
docker compose -f srcs/docker-compose.yml logs -f mariadb
docker compose -f srcs/docker-compose.yml restart
docker compose -f srcs/docker-compose.yml down
```

Open a shell inside a container:
```bash
docker exec -it nginx sh
docker exec -it wordpress sh
docker exec -it mariadb sh
```

### Volume commands
```bash
docker volume ls
docker volume inspect db_data
docker volume inspect wp_data
```

### Network and image commands
```bash
docker network ls
docker network inspect backend_network
docker images
docker ps
```

### Makefile commands
```bash
make build
make up
make down
make clean
make re
```

## Data storage and persistence
### What data is stored
- **MariaDB data** (WordPress database): stored in the `db_data` named volume
- **WordPress files** (WordPress core files and site content): stored in the `wp_data` named volume

### Where data is stored on the host
The named volumes are configured in `srcs/docker-compose.yml` to use local host paths:

- `/home/gahmed/data/mariadb` -> MariaDB volume (`db_data`)
- `/home/gahmed/data/wordpress` -> WordPress volume (`wp_data`)

These are Docker **named volumes** (configured with `driver_opts`), not direct bind mounts in the service definitions.

### How persistence works
- Data persists across container restarts and `make down` because the volumes remain.
- Data is removed when volumes are removed (for example with `make clean`, which runs `docker compose ... down -v --rmi local --remove-orphans`).

### Quick persistence check
1. Start the stack and create or edit content in WordPress.
2. Run `make down` (or restart the containers).
3. Run `make up` again.
4. Confirm the content is still present in WordPress and the database.
