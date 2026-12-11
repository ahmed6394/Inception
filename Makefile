COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_DIR = srcs/db_data

.PHONY: build up down clean restart

build:
    $(COMPOSE) build

up:
    mkdir -p $(DATA_DIR)
    $(COMPOSE) up -d --build

down:
    $(COMPOSE) down

clean:
    $(COMPOSE) down -v --rmi local

restart:
    $(COMPOSE) down
    mkdir -p $(DATA_DIR)
    $(COMPOSE) up -d --build