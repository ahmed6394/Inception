NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_DIR = /home/gahmed/data

all: up

build:
	$(COMPOSE) build

up:
	mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

clean:
	$(COMPOSE) down -v --rmi local --remove-orphans

re: clean up

.PHONY: all build up down clean re