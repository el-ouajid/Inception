# Developer Documentation

## Setup from scratch

Prerequisites: a Linux VM with Docker + Docker Compose plugin, and `make`.

Copy the environment template:
```sh
cp srcs/.env.example srcs/.env
```
Edit `srcs/.env` and fill all four password fields with distinct strong passwords before starting the services. Adjust the domain and account details for your environment.
`.env` holds all credentials — never commit it, make sure it's in
`.gitignore`.

## Build and launch

```
make
```
This creates the host data folders, then runs
`docker compose -f srcs/docker-compose.yml up -d --build`, which builds
each service's own Dockerfile and starts all three containers.

Other commands: `make down` (stop), `make clean` (stop + remove volumes),
`make fclean` (also delete host data folder), `make re` (full rebuild).

## Managing containers and volumes

- `docker ps -a` — list containers
- `docker logs -f <name>` — follow a container's logs
- `docker exec -it <name> bash` — get a shell inside a container
- `docker volume ls` — list volumes
- `docker exec -it mariadb mariadb -u root -p` — log into the database

## Where data lives

Two named volumes, both stored on the host under `/home/mel-ouaj/data`:

| Volume    | Mounted at (container) | Host path                       |
|-----------|--------------------------|-----------------------------------|
| `db_data` | `/var/lib/mysql`        | `/home/mel-ouaj/data/db`         |
| `wp_data` | `/var/www/html`         | `/home/mel-ouaj/data/wordpress`  |

This data persists across `make down` and container restarts. It's only
deleted by `make clean`.
