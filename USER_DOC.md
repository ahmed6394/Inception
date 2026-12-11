# User Documentation

## Services provided
This stack provides a small WordPress website infrastructure with 3 services:

- **NGINX**: Web server and the only public entrypoint. It serves the website over HTTPS (TLSv1.2/TLSv1.3) on port `443`.
- **WordPress (PHP-FPM)**: Runs the WordPress application (CMS) and processes PHP requests.
- **MariaDB**: Database server used by WordPress to store site content, users, and settings.

The services run in separate Docker containers and communicate through an internal Docker network.

## Start and stop the project
Run these commands from the repository root.

### Start the project
```bash
make up
```

This creates the required data directories (if needed) and starts the containers with Docker Compose.

### Stop the project
```bash
make down
```

This stops and removes the containers, but keeps the named volumes (your WordPress files and MariaDB data).

### Other useful commands
```bash
make build   # Build images only
make clean   # Stop containers and remove volumes/local images (deletes project data)
make re      # Rebuild the full stack
```

**Note:** `make clean` removes Docker volumes, so it deletes the stored website/database data.

## Access the website and administration panel
### Website
- URL: `https://gahmed.42.fr`

Because the TLS certificate is self-signed, your browser may show a security warning. For local evaluation, you can proceed after accepting the warning.

### WordPress administration panel
- Admin URL: `https://gahmed.42.fr/wp-admin`

Log in with the WordPress administrator username configured in `srcs/.env` (`WP_ADMIN_USER`) and the password stored in `secrets/wp_admin_password.txt`.

## Locate and manage credentials
Credentials are stored locally and must **not** be committed to Git.

### Secret files (passwords)
Located in the `secrets/` folder:
- `secrets/db_root_password.txt` - MariaDB root password
- `secrets/db_password.txt` - MariaDB WordPress database user password
- `secrets/db_admin_password.txt` - MariaDB admin user password
- `secrets/wp_admin_password.txt` - WordPress admin password
- `secrets/wp_password.txt` - WordPress regular user password

To manage credentials:
1. Edit the corresponding file in `secrets/`.
2. Restart the stack if needed:
   ```bash
   make down
   make up
   ```
3. If you change database passwords after MariaDB has already been initialized, you may need to reset the data volumes (destructive) and start again:
   ```bash
   make clean
   make up
   ```

### Non-secret configuration
Located in `srcs/.env`:
- Domain and site URL
- Database name and database usernames
- WordPress admin/user usernames and emails

## Check that the services are running correctly
### 1. Check container status
```bash
docker compose -f srcs/docker-compose.yml ps
```

You should see `nginx`, `wordpress`, and `mariadb` running. `mariadb` should become `healthy`.

### 2. Check logs
```bash
docker compose -f srcs/docker-compose.yml logs -f
```

Or check a single service:
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### 3. Check website access
- Open `https://gahmed.42.fr` in a browser.
- Open `https://gahmed.42.fr/wp-admin` and confirm the WordPress login page loads.

### 4. Quick Docker check
```bash
docker ps
```

This confirms the containers are up and that only port `443` is published for NGINX.
