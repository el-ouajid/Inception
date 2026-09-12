#!/bin/bash
 
echo "MariaDB container starting..."
 
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql
 
if [ ! -f "/var/lib/mysql/.initialized" ]; then
 
    echo "First initialization..."
 
    echo "Creating system tables..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null
 
    mariadbd --user=mysql --skip-networking &
 
    MYSQL_PID=$!
 
    echo "Waiting for MariaDB..."
 
    until mariadb-admin ping --silent; do
        sleep 1
    done
 
    echo "MariaDB is ready. Creating database and user..."
 
    mariadb -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF
 
    if [ $? -ne 0 ]; then
        echo "Database initialization failed!"
        kill "$MYSQL_PID"
        exit 1
    fi
 
    touch /var/lib/mysql/.initialized
 
    echo "Database initialized successfully."
 
    mariadb-admin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown
 
    wait "$MYSQL_PID"
 
else
 
    echo "MariaDB already initialized. Skipping initialization."
 
fi
 
echo "Starting MariaDB..."
 
exec mariadbd --user=mysql --console
 
