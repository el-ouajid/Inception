*This project has been created as part of the 42 curriculum by mel-ouaj*

# Inception

## Description

Inception is a system administration project whose goal is to build a small,
self-hosted web infrastructure entirely out of Docker containers that you
write and configure yourself, orchestrated with Docker Compose.

The stack served under `https://mel-ouaj.42.fr` consists of three services,
each running in its own container, built from its own hand-written
`Dockerfile`:

- **NGINX** — the single entry point into the infrastructure, serving HTTPS
  only (TLSv1.2/TLSv1.3) on port 443, and reverse-proxying PHP requests to
  the WordPress container.
- **WordPress + php-fpm** — the application layer, running WordPress on
  PHP-FPM, with no web server bundled in.
- **MariaDB** — the database layer, storing WordPress's data, with no web
  server bundled in.

Each service's data that needs to survive a container restart (the database
and the WordPress site files) is kept in Docker named volumes, bind-mounted
to `/home/mel-ouaj/data` on the host so the data lives independently of any
container's lifecycle.

## Instructions

### Prerequisites
- A Linux virtual machine with Docker and the Docker Compose plugin
  installed.
- `mel-ouaj.42.fr` resolving to the VM's local IP (e.g. via an entry in
  `/etc/hosts`).

### Setup
1. Clone this repository.
2. Fill in `srcs/.env` with your own values (database name/user, WordPress
   admin/user credentials, domain name.
3. From the repository root, run:
   ```
   make
   ```
   This creates the host data directories and builds/starts all three
   containers via Docker Compose.
4. Visit `https://mel-ouaj.42.fr` in a browser. Your certificate is
   self-signed, so you'll need to accept the browser's security warning.


## Project description

### Docker and the sources included
Every image is built from a Dockerfile written for this project — nothing is
pulled pre-built from Docker Hub except the base OS image (`debian:bookworm`).
Each service's Dockerfile, entrypoint script, and configuration files live
under `srcs/requirements/<service>/`, keeping each service's build context
fully self-contained. `docker-compose.yml` wires the three images together
on a shared Docker network, attaches the two named volumes, and is invoked
by the root `Makefile`.

### Virtual Machines vs Docker
A VM virtualizes an entire machine, including its own kernel, which makes it
heavier to run and slower to start, but gives very strong isolation. A
Docker container shares the host's kernel and only isolates the process
itself (via namespaces and cgroups), which makes it far lighter and faster
to start, at the cost of slightly weaker isolation than a full VM. This
project deliberately combines both: the whole infrastructure runs inside one
VM (as required by the subject), and each service inside that VM runs in its
own lightweight container, rather than each service getting its own full VM.

### Secrets vs Environment Variables
Both are ways to pass configuration into a container without hardcoding it
in a Dockerfile. Environment variables (used here, sourced from `srcs/.env`)
are simple and readable by any process in the container and, on the host,
by anyone able to run `docker inspect`. Docker secrets are designed
specifically for sensitive values: they're mounted as files inside the
container's memory-only filesystem, never appear in `docker inspect` output,
and aren't baked into any image layer. This project uses `.env` variables
for all configuration (as the subject requires at minimum), which is
adequate for a local/school VM, though Docker secrets would be the stronger
choice for anything closer to production.

### Docker Network vs Host Network
With `network: host`, a container shares the host's network stack directly —
no isolation, and every port a service binds to is immediately exposed on
the host. With a user-defined bridge network (used here, `inception`),
containers get their own private network and can reach each other by
service name through Docker's internal DNS, while staying invisible to the
outside world unless a port is explicitly published. Only `nginx` publishes
a port (443) to the host; `mariadb` and `wordpress` are reachable only from
inside the `inception` network.

### Docker Volumes vs Bind Mounts
A bind mount points directly at an arbitrary path on the host and is fully
managed by whatever's already there. A named volume is managed by Docker
itself and is the mechanism the subject requires for persistent data. This
project uses named volumes (`db_data`, `wp_data`) configured with the
`local` driver's bind `driver_opts`, which gives the reliability and
Docker-managed lifecycle of a named volume while still storing the actual
files at a predictable host path (`/home/mel-ouaj/data`), as the subject
requires.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [WordPress Codex](https://codex.wordpress.org/)
- [WP-CLI documentation](https://wp-cli.org/)
- [NGINX documentation](https://nginx.org/en/docs/)

### AI usage
An AI assistant (Claude) was used as both a learning tool and a productivity tool throughout this project — Generating the project roadmap and to understand Docker concepts (image layers, networking, volumes) in depth, Every suggestion was tested and understood before being kept in the final project.
