## 1. simple explanation of docker-network.
A Docker network is a private virtual network that Docker creates so containers can communicate with each other.
- Containers on the same Docker network can talk to each other using their service/container name as the hostname (e.g., mariadb, wordpress).
- Containers on different networks are isolated unless you connect them.
- It also helps control exposure: containers can communicate internally without publishing every port to your machine.
In your project: nginx, wordpress, and mariadb are on the same network (backend_network), so NGINX can reach WordPress and WordPress can reach MariaDB internally, while only NGINX port 443 is exposed to the host.

## 2. connect DB
```bash
docker exec -it mariadb sh -c 'mariadb -uroot -p"$(cat /run/secrets/db_root_password)"'
SHOW DATABASES;
USE wordpress;
SHOW TABLES;
SELECT User, Host FROM mysql.user;
```


## 3.How Docker and docker compose work?
- Docker packages an app and its dependencies into an image (built from a Dockerfile). When you run an image, Docker creates a container — an isolated process with its own filesystem, network, and runtime.
- Docker Compose manages a multi-container app using one YAML file (docker-compose.yml). You define services, networks, volumes, and ports, then run everything together with commands like docker compose up / down. Compose also connects services on a shared network so they can reach each other by service name (e.g., wordpress -> mariadb).

## 4. The difference between a Docker image used with docker compose and without docker compose
The Docker image is the same in both cases. The difference is how you run/manage it:
- Without Docker Compose: you run it manually with docker run and pass options yourself (ports, env vars, volumes, network, name), usually one container at a time.
- With Docker Compose: you define the image/service in docker-compose.yml, and Compose runs it as part of a full stack with shared settings (networks, volumes, dependencies) using one command.


## 5. The benefit of Docker compared to VMs
- Lighter and faster: Docker containers share the host kernel, while VMs include a full guest OS, so containers start quicker and use less CPU/RAM/disk.
- More efficient and portable: you can run more apps on the same machine, and the same Docker image runs consistently across environments.
