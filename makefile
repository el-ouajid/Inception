NAME = inception
COMPOSE = docker compose -f srcs/docker-compose.yml

all :
	$(COMPOSE) up -d --build

down :
	$(COMPOSE) down

clean :
	$(COMPOSE) down -v

re :
	$(COMPOSE) down -v
	$(COMPOSE) up -d --build

.PHONY : all down clean re