#!/usr/bin/env bash
# restore.sh: put back a backup made by backup.sh. This REPLACES the current n8n database and data folder,
# and sets N8N_VERSION in .env back to the version the backup was made with (that is your rollback).
# Usage:   ./restore.sh backups/<folder>
set -euo pipefail
cd "$(dirname "$0")"
SRC="${1:?Usage: ./restore.sh backups/<folder>}"
OLD_VERSION="$(grep '^N8N_VERSION=' "$SRC/.env" | cut -d= -f2)"
sed -i.bak "s/^N8N_VERSION=.*/N8N_VERSION=$OLD_VERSION/" .env
set -a
# shellcheck source=/dev/null
. ./.env
set +a
echo "Restoring $SRC (n8n $OLD_VERSION)"
docker compose stop n8n
docker compose up -d --wait postgres
echo "1/2 Database"
docker compose exec -T postgres dropdb -U "$POSTGRES_USER" --if-exists --force "$POSTGRES_DB"
docker compose exec -T postgres createdb -U "$POSTGRES_USER" "$POSTGRES_DB"
docker compose exec -T postgres pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --no-owner --exit-on-error < "$SRC/database.dump"
echo "2/2 n8n data folder"
docker compose run --rm --no-deps -T --user root --entrypoint sh n8n -c \
  'find /home/node/.n8n -mindepth 1 -delete && tar -xzf - -C /home/node/.n8n && chown -R node:node /home/node/.n8n' < "$SRC/n8n-data.tar.gz"
docker compose up -d n8n
echo "Done: n8n $OLD_VERSION with the data from $SRC"
