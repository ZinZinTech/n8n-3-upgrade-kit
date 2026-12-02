#!/usr/bin/env bash
# make-test-copy.sh: build a copy of your n8n from a backup in ../n8n-test, on another port, with the n8n version
# you want to test. Your real n8n keeps running untouched.
# Usage:   ./make-test-copy.sh backups/<folder> 3.4.1 [port, default 5680]
# The copy has your credentials and published workflows. To stop its schedules and triggers from running a
# second time (emails, posts, payments...), it unpublishes every workflow in the copy. Set KEEP_PUBLISHED=1 to skip that.
set -euo pipefail
cd "$(dirname "$0")"
SRC="$(cd "${1:?Usage: ./make-test-copy.sh backups/<folder> <n8n version> [port]}" && pwd)"
NEW_VERSION="${2:?Give the n8n version to test, for example 3.4.1}"
PORT="${3:-5680}"
TEST_DIR="$(cd .. && pwd)/n8n-test"
mkdir -p "$TEST_DIR"
cp docker-compose.yml "$TEST_DIR/"
[ -f docker-compose.override.yml ] && cp docker-compose.override.yml "$TEST_DIR/"
cp "$SRC/.env" "$TEST_DIR/.env"
sed -i.bak "s/^N8N_PORT=.*/N8N_PORT=$PORT/; s/^N8N_VERSION=.*/N8N_VERSION=$NEW_VERSION/" "$TEST_DIR/.env" && rm -f "$TEST_DIR/.env.bak"
grep -q '^N8N_PORT=' "$TEST_DIR/.env" || echo "N8N_PORT=$PORT" >> "$TEST_DIR/.env"
[ -d files ] && cp -a files "$TEST_DIR/"
cd "$TEST_DIR"
set -a
# shellcheck source=/dev/null
. ./.env
set +a
docker compose pull -q --policy missing || { echo "Could not download the n8n image. If Docker Hub says 'toomanyrequests', wait a few minutes or run docker login."; exit 1; }
docker compose up -d --wait postgres
echo "1/2 Database"
docker compose exec -T postgres pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --no-owner --exit-on-error < "$SRC/database.dump"
echo "2/2 n8n data folder"
docker compose run --rm --no-deps -T --user root --entrypoint sh n8n -c \
  'tar -xzf - -C /home/node/.n8n && chown -R node:node /home/node/.n8n' < "$SRC/n8n-data.tar.gz"
if [ "${KEEP_PUBLISHED:-0}" != "1" ]; then
  docker compose run --rm --no-deps n8n unpublish:workflow --all
fi
docker compose up -d n8n
echo "Test copy: http://localhost:$PORT (n8n $NEW_VERSION)"
