#!/bin/bash
set -e

psql \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  --set=cita_user="$CITA_DB_USER" \
  --set=cita_password="$CITA_DB_PASSWORD" \
  <<'SQL'

CREATE ROLE :"cita_user"
    WITH LOGIN
    PASSWORD :'cita_password';

CREATE DATABASE cita
    OWNER :"cita_user";

SQL

