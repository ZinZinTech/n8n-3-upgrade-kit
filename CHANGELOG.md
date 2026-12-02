# Changelog

## v1.0.0 (2026-12-02)

First release, tested on 1 December 2026: n8n 2.45.4 → 2.49.9 → 3.4.1, Docker Compose, Postgres 16.

- `docker-compose.yml` and `.env.example`: n8n + Postgres with the n8n version pinned in `.env`, and `N8N_RUNNERS_TASK_TIMEOUT=300` so Code nodes keep the 2.x limit of 5 minutes.
- `backup.sh`: database, n8n data folder and `.env` in one timestamped folder.
- `make-test-copy.sh`: a second n8n from a backup, on another port and n8n version, with every workflow unpublished.
- `restore.sh`: puts a backup back, including the n8n version it was made with.
- `CHECKLIST.md`: the upgrade in 8 steps.
