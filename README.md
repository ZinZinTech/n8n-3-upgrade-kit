# n8n 3.0 upgrade kit

[![CI](https://github.com/ZinZinTech/n8n-3-upgrade-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/ZinZinTech/n8n-3-upgrade-kit/actions/workflows/ci.yml)
[![Tested on n8n 2.49.9 → 3.4.1](https://img.shields.io/badge/tested%20on-n8n%202.49.9%20%E2%86%92%203.4.1-EA4B71)](CHECKLIST.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-5FB069)](LICENSE)
[![Watch the video](https://img.shields.io/badge/YouTube-watch%20the%20video-FF0000?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=h1q-BDv_kTU)

Upgrade a self-hosted n8n (Docker Compose + Postgres) to 3.0 without breaking it: a pinned Compose setup, scripts to back up, test the upgrade on a copy and roll back, and the step-by-step checklist they were tested with.

Since 1 December 2026, `n8nio/n8n:latest` is n8n 3.x. In our test, a plain `docker compose pull` on a test instance with 8 sample workflows broke 4 of them, and n8n started as if nothing was wrong. Moving to 3.x is one way: going back means restoring a backup. This kit is the safe path, run for real on 1 December 2026 (n8n 2.45.4 → 2.49.9 → 3.4.1).

## What's inside

| File | What it does |
|---|---|
| [`CHECKLIST.md`](CHECKLIST.md) | The upgrade in 8 steps, with what the test found at each step |
| [`docker-compose.yml`](docker-compose.yml) | n8n + Postgres, with the n8n version pinned in `.env` |
| [`.env.example`](.env.example) | Settings to copy into `.env` |
| [`backup.sh`](backup.sh) | Backs up the database (`pg_dump`), the n8n data folder and `.env` to `backups/<date_time>/` |
| [`make-test-copy.sh`](make-test-copy.sh) | Builds a copy of your n8n from a backup in `../n8n-test`, on another port, with the version you want to test |
| [`restore.sh`](restore.sh) | Puts a backup back, including the n8n version it was made with: your rollback |

## Requirements

- Docker with the Compose plugin (`docker compose`). Tested on Linux with Docker 29.9 and Compose 5.7; the scripts avoid GNU-only options, so macOS should work too.
- n8n running from the Docker image with Postgres. On SQLite, see step 5 of the checklist.
- Your Compose project uses the service names `postgres` and `n8n`, and `.env` has `POSTGRES_USER`, `POSTGRES_DB` and `N8N_VERSION`. If yours differ, change the names in the scripts first.

## Quick start

Copy the scripts next to your own `docker-compose.yml` and `.env` (or start from the files here), then:

```bash
chmod +x backup.sh restore.sh make-test-copy.sh

./backup.sh                                     # 1. back up the database, the data folder and .env
./make-test-copy.sh backups/<folder> 3.4.1      # 2. test 3.4.1 on a copy at http://localhost:5680
./restore.sh backups/<folder>                   # 3. only if you need to go back
```

New install? `cp .env.example .env`, set the passwords and a new encryption key (`openssl rand -hex 24`), then `docker compose up -d`.

## The upgrade, in short

1. **Pin your version.** `image: n8nio/n8n:${N8N_VERSION}` in Compose, the exact version in `.env`. Pause auto-updaters such as Watchtower.
2. **Update to the newest 2.x** first (2.49.9 on 1 Dec 2026). Its Migration Report has the most checks.
3. **Read the Migration Report** (Settings → Migration report), including the Instance issues tab.
4. **Fix it on 2.x.** Use Migrate where it's offered, replace the rest by hand, and compare the output, not just the green checks.
5. **Back up three things:** the database, the n8n data folder and `.env` (it holds the encryption key).
6. **Upgrade a copy first.** Run each workflow by hand on the copy and compare.
7. **Upgrade for real**, then check the log and tomorrow's scheduled executions.
8. **Way back:** restore the backup. Setting the version back alone is not a rollback.

The details, the commands and what broke at each step are in [`CHECKLIST.md`](CHECKLIST.md).

## Troubleshooting

| You see | What it means |
|---|---|
| `toomanyrequests` on `docker compose pull` | Docker Hub's limit for anonymous pulls. Wait a few minutes, or `docker login`. |
| `Task execution timed out after 60 seconds` | 3.0 stops Code nodes after 60 s (2.x: 300 s). Keep `N8N_RUNNERS_TASK_TIMEOUT=300` in the n8n environment. |
| A workflow shows "Failed publish" after the upgrade | It still uses a node that 3.0 removed. Search the log for `cannot run`, fix it on 2.x, or restore your backup. |
| n8n warns about Postgres 16 | n8n supports Postgres 17+, and 16 with compatibility support. That is separate from the n8n upgrade: never change the Postgres major version without a dump and restore. |
| n8n won't start: address `::` is not available | Docker without IPv6. Add `N8N_LISTEN_ADDRESS=0.0.0.0` to the n8n environment, for example in a `docker-compose.override.yml` (`make-test-copy.sh` copies that file too). |

## Safety

- `restore.sh` replaces the current database and data folder. Run `backup.sh` first if you might want the current state back.
- `make-test-copy.sh` unpublishes every workflow in the copy, so schedules and triggers don't run twice (set `KEEP_PUBLISHED=1` to skip that). Your real n8n keeps running.
- A backup contains your encryption key and passwords. Keep it private, and keep a copy off the server. `.gitignore` keeps `.env` and `backups/` out of Git.
- Read a script before you run it on your server. The kit comes without warranty (see the license).

## Video

Watch the full walkthrough (9 min): [n8n 3.0 Is Out: Upgrade Self-Hosted n8n Without Breaking It](https://www.youtube.com/watch?v=h1q-BDv_kTU), on the YouTube channel [ZinZinTech | AI Automation](https://www.youtube.com/@ZinZinTechNL).

## Contributing

Found a problem, or tested a different setup (another Postgres version, Docker Swarm, a newer n8n)? Open an issue or a pull request. Please say which n8n and Docker versions you used.

## License

[MIT](LICENSE) © 2026 ZinZinTech.

Not affiliated with or endorsed by n8n GmbH. n8n is a trademark of n8n GmbH.
