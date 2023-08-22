#!/bin/sh

set -e
set -u

if [ -n "$POSTGRES_DATABASES" ]; then
    for db in $(echo $POSTGRES_DATABASES | tr ',' ' '); do
        echo "creating user and db '$db'"
        psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
            CREATE USER $db;
            CREATE DATABASE $db;
            GRANT ALL PRIVILEGES ON DATABASE $db TO $db;
EOSQL
    done
fi
