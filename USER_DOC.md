# User Documentation

## Services

- **nginx** — serves the website over HTTPS. The only service reachable
  from outside.
- **wordpress** — runs the WordPress site (PHP-FPM).
- **mariadb** — stores the WordPress database.

`wordpress` and `mariadb` are only reachable from inside the Docker network,
not directly from the host.

## Start and stop

- Start: `make`
- Stop (keeps data): `make down`
- Stop and delete data: `make clean`
- Rebuild everything: `make re`

## Access the site

- Website: `https://mel-ouaj.42.fr`
- Admin dashboard: `https://mel-ouaj.42.fr/wp-admin`

The certificate is self-signed, so the browser will show a warning — this
is expected, just accept it.

There are two WordPress accounts: an **administrator** (full access to
`/wp-admin`) and a regular **user** (can log in and comment/post, no admin
access).

## Credentials

All credentials are in `srcs/.env`:

- `MYSQL_ROOT_PASSWORD`, `MYSQL_USER` / `MYSQL_PASSWORD` — database
- `WP_ADMIN_USER` / `WP_ADMIN_PASSWORD` — WordPress admin account
- `WP_USER` / `WP_USER_PASSWORD` — WordPress regular user account

## Check everything is running

```
docker ps
```
All three containers (`nginx`, `wordpress`, `mariadb`) should show `Up`.

```
docker logs <container_name>
```
to check a specific service if something looks wrong.
