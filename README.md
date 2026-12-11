*This project has been created as part of the 42 curriculum by gahmed.*

## Description
Inception is a 42 system administration and DevOps project. The goal is to build a small infrastructure with Docker Compose, where each service runs in its own container and is built from a custom Dockerfile.

This stack deploys a WordPress website served by NGINX over HTTPS only, with MariaDB as the database backend. The services communicate through a dedicated Docker network, and persistent data is stored in Docker named volumes.

## Instructions
### Prerequisites
- A Linux virtual machine (recommended for 42 evaluation)
- Docker and Docker Compose installed
- `make` installed

### Configuration
1. Map the domain to your local machine (for this setup, in `/etc/hosts` on the VM):
   ```bash
   127.0.0.1 gahmed.42.fr
   ```

2. Create the local secret files in `secrets/` (do not commit real values):
   - `secrets/db_root_password.txt`
   - `secrets/db_password.txt`
   - `secrets/db_admin_password.txt`
   - `secrets/wp_admin_password.txt`
   - `secrets/wp_password.txt`

   Each file should contain only the secret value.

3. Review non-secret configuration in `srcs/.env`:
   - Domain and site URL
   - MariaDB database name and users
   - WordPress admin/user names and emails

### Build and run
From the repository root:

```bash
make build
make up
```

Useful commands:

```bash
make down    # Stop and remove containers
make clean   # Stop containers and remove volumes/local images created by Compose
make re      # Rebuild the full stack
```

### Access
- Website: `https://gahmed.42.fr`
- NGINX is the only published entrypoint and listens on port `443` with TLSv1.2/TLSv1.3.

## Project Description
### Docker usage and project sources
This project uses Docker to package each service with its runtime dependencies and Docker Compose to orchestrate the full stack.

Included sources:
- `Makefile`: entry point for building/running/cleaning the stack (`docker compose -f srcs/docker-compose.yml ...`).
- `srcs/docker-compose.yml`: defines the `nginx`, `wordpress`, and `mariadb` services, the Docker network, secrets, and named volumes.
- `srcs/.env`: non-secret environment variables (domain, database name/users, WordPress settings).
- `srcs/requirements/nginx/`: Dockerfile, NGINX config (`conf/nginx.conf`), and startup script (`tools/entrypoint.sh`) that generates a self-signed TLS certificate.
- `srcs/requirements/mariadb/`: Dockerfile and initialization script (`tools/initdb.sh`) that initializes MariaDB and creates users/database using Docker secrets.
- `srcs/requirements/wordpress/`: Dockerfile, PHP-FPM pool config (`tools/php.conf`), and setup script (`tools/setup-wp.sh`) that installs/configures WordPress with WP-CLI.
- `secrets/`: local secret files mounted into containers at runtime as Docker secrets (not committed).

### Main design choices
- **One service per container:** NGINX, WordPress (PHP-FPM), and MariaDB are isolated into separate containers.
- **Custom images:** each service is built from a local Dockerfile (Debian-based image chosen for this setup).
- **Single HTTPS entrypoint:** only NGINX publishes port `443`; TLS is restricted to TLSv1.2 and TLSv1.3.
- **No infinite-loop startup hacks:** containers run their main process in the foreground (`nginx -g "daemon off;"`, `mariadbd`, `php-fpm -F`).
- **Secrets for credentials:** passwords are read from `/run/secrets/...` inside containers; `.env` stores non-sensitive values only.
- **Persistent named volumes:** WordPress files and MariaDB data use Docker named volumes configured to store data under `/home/gahmed/data/...` on the host.
- **Automatic restart:** services are configured with Docker restart policies to recover after crashes.

### Comparisons
#### Virtual Machines vs Docker
- **Virtual Machines:** virtualize a full machine including a guest OS. They provide strong isolation but are heavier, use more resources, and start slower.
- **Docker containers:** isolate applications at the process/filesystem level while sharing the host kernel. They are lightweight, start quickly, and make environments easier to reproduce.
- **Project choice:** Docker fits this project because we need multiple isolated services (NGINX, WordPress, MariaDB) that are easy to build, run, and connect together.

#### Secrets vs Environment Variables
- **Environment variables:** convenient for configuration, but sensitive values can be exposed through logs, process inspection, or accidentally committed files.
- **Secrets:** intended for confidential data (passwords/keys) and are mounted as files at runtime, reducing accidental exposure.
- **Project choice:** database and WordPress passwords are stored as Docker secrets; non-sensitive settings (domain, DB name, usernames, emails) stay in `.env`.

#### Docker Network vs Host Network
- **Host network:** containers share the host's network stack directly. This removes network isolation and can cause port conflicts.
- **Docker network:** provides isolated container networking with built-in DNS/service-name resolution between containers.
- **Project choice:** a custom bridge network (`backend_network`) lets containers communicate internally (`wordpress`, `mariadb`), while only NGINX exposes port `443` to the host.

#### Docker Volumes vs Bind Mounts
- **Bind mounts:** directly map a host path into a container. They are simple and explicit but tightly coupled to host paths and setup.
- **Docker volumes:** managed by Docker and designed for persistent container data; they can also use local driver options to map to a specific host location.
- **Project choice:** Docker named volumes are used (as required) and configured with `driver_opts` to persist data in `/home/gahmed/data/mariadb` and `/home/gahmed/data/wordpress`.

## Resources
### Classic references
- Docker Docs: https://docs.docker.com/
- Docker Compose Docs: https://docs.docker.com/compose/
- Dockerfile reference: https://docs.docker.com/reference/dockerfile/
- Docker storage volumes: https://docs.docker.com/engine/storage/volumes/
- Docker secrets: https://docs.docker.com/engine/swarm/secrets/
- NGINX documentation: https://nginx.org/en/docs/
- NGINX HTTPS configuration: https://nginx.org/en/docs/http/configuring_https_servers.html
- MariaDB Knowledge Base: https://mariadb.com/kb/en/documentation/
- WordPress Documentation: https://wordpress.org/documentation/
- WP-CLI Handbook: https://developer.wordpress.org/cli/commands/

### AI usage
AI was used for:
- Reviewing the repository against the Inception subject requirements and identifying compliance issues.
- Drafting and refining the README structure/content to match the subject requirements.

