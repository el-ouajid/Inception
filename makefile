NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_PATH = /home/mel-ouaj/data

all : setup
	$(COMPOSE) up -d --build

setup:
	mkdir -p $(DATA_PATH)/db
	mkdir -p $(DATA_PATH)/wordpress

down :
	$(COMPOSE) down

clean : down
	sudo rm -rf $(DATA_PATH)

re : down all

.PHONY : all setup down clean re