#!/usr/bin/env bash
# backup.sh: back up a Docker Compose n8n + Postgres install.
# Saves 3 things: the database, the n8n data folder (/home/node/.n8n), and .env (with your encryption key).
# Run it in the folder with your docker-compose.yml:   ./backup.sh
set -euo pipefail
cd "$(dirname "$0")"
set -a
# shellcheck source=/dev/null
. ./.env
set +a
DEST="backups/$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$DEST"
echo "1/3 Database"
docker compose exec -T postgres pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc > "$DEST/database.dump"
echo "2/3 n8n data folder"
docker compose exec -T n8n tar -czf - -C /home/node/.n8n . > "$DEST/n8n-data.tar.gz"
echo "3/3 .env and docker-compose.yml"
cp .env docker-compose.yml "$DEST/"
chmod -R go-rwx "$DEST"
echo "Saved to $DEST (n8n $N8N_VERSION)"
du -sh "$DEST"/.env "$DEST"/*
