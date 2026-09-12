FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
        mariadb-server \
        mariadb-client

COPY tools/init.sh /usr/local/bin/init.sh
COPY conf/mariadb.cnf /etc/mysql/mariadb.conf.d/mariadb.cnf

RUN chmod +x /usr/local/bin/init.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/init.sh"]