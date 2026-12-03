# n8n 3.0 upgrade checklist (self-hosted, Docker)

Tested on 1 Dec 2026 on a test n8n with 8 sample workflows: 2.45.4 → 2.49.9 → 3.4.1, Docker Compose with Postgres 16.
Video: [n8n 3.0 Is Out: Upgrade Self-Hosted n8n Without Breaking It](https://www.youtube.com/watch?v=h1q-BDv_kTU) on ZinZinTech | AI Automation. Scripts and setup: [README](README.md).

## Facts as of 1 Dec 2026
- Docker Hub: `n8nio/n8n:latest` and `:stable` = **3.4.1**, `:beta` = 3.5.0. A `pull` with `latest` (or no tag) moves you to 3.x.
- n8n: moving to 3.x is **one way**; going back means restoring a backup. 2.x gets security and critical fixes for **12 months** after the 3.x stable release; new features ship on 3.x only.
- 3.0 runs only from the Docker image. Installed with `npm` or `npx n8n`? Move to Docker first.
- The Migration Report (Settings → Migration Report) exists from 2.39. The newest 2.x has the newest report: 2.39 is missing at least 9 of the checks in 2.49.9.

## The steps
1. **Pin your version.** In docker-compose.yml: `image: n8nio/n8n:${N8N_VERSION}` and in .env `N8N_VERSION=<what you run now>`. Check with `docker compose exec n8n n8n --version`. Pause auto-updaters (Watchtower) for n8n.
2. **Update to the newest 2.x** (2.49.9 on 1 Dec 2026): change N8N_VERSION, `docker compose pull`, `docker compose up -d`. Read the startup log: it lists the settings whose defaults change.
3. **Read the Migration Report.** Fix "Upgrade blocked" and "Executions will fail" first, then "Executions might fail", "Behavior changes", "Capability removed". Check the Instance issues tab too. Export CSV if you want a list.
4. **Fix on 2.x.**
   - Migrate button (in my test: Cron, HTML Extract, Read PDF, Write Binary File). It saves a new version; publish it when it's tested.
   - By hand: Function / Function Item → Code; Interval → Schedule Trigger; Read Binary Files → Read/Write Files from Disk; Convert to/from binary data → Convert to File / Extract from File; OpenAI Model → OpenAI Chat Model; AI Agent v1 → latest AI Agent. Item Lists with "Fields to Split By" → Summarize, by hand (Migrate refuses it).
   - Compare the output, not just the green checks. In my test, Summarize moved a CSV column from first to last.
   - Workflows nobody uses: mark Won't fix.
   - Publish the fixed versions, then Refresh: the report should say N of N compatible.
5. **Back up three things:** the database (`pg_dump`), the n8n data folder (/home/node/.n8n), and .env (encryption key). `./backup.sh` does all three. On SQLite the database is a file in the data folder: stop n8n, then copy the folder. Copy the backup off the server.
6. **Upgrade a copy first:** `./make-test-copy.sh backups/<folder> 3.4.1` → a second n8n on port 5680. It unpublishes everything in the copy so schedules don't run twice. Run each workflow by hand, compare the output, publish one to check it activates.
   - Code nodes over 60 s: "Task execution timed out after 60 seconds" → add `- N8N_RUNNERS_TASK_TIMEOUT=300` to the n8n environment.
   - From n8n's breaking-changes page (not in my test): unverified community nodes stop loading unless `N8N_UNVERIFIED_PACKAGES_ENABLED=true`; a Slack Trigger needs the Signing Secret on its credential; a volume mounted at `~/.n8n/binaryData` must move to `~/.n8n/storage` (n8n won't start if both exist); the Compression node limits drop to 256 MiB / 1,000 entries; Import from URL is gone from the editor.
7. **Upgrade for real:** same environment changes, `N8N_VERSION=3.4.1`, `docker compose pull`, `docker compose up -d`. Check `docker compose logs n8n | grep -E 'version change|cannot run'` and the workflow list (no "Failed publish"). The next day, check Executions for your scheduled workflows. Keep the backup.
8. **If it goes wrong:** `./restore.sh backups/<folder>` puts back the database, the data folder and the old N8N_VERSION. Only changing the version back is not a rollback: 2.49.9 starts on the upgraded database, but the 21 database changes from 3.4.1 stay.

## Good to know
- `docker compose pull` says `toomanyrequests`: Docker Hub's download limit for anonymous pulls. Wait a few minutes or `docker login`.
- n8n warns about Postgres 16 ("compatibility support only, upgrade to 17 or newer"). That is separate from the n8n upgrade: don't change the Postgres image tag without a dump and restore.
- The 3.4.1 image tagged `stable` still calls itself a release candidate (`releaseChannel: rc`, browser tab "n8n[RC]").

## Sources (read 1 Dec 2026)
- n8n blog, "Introducing n8n 3.0" (27 Oct 2026): https://blog.n8n.io/introducing-n8n-v3
- n8n 3.0 breaking changes: https://docs.n8n.io/changelog/v30-breaking-changes
- n8n 3.0 Migration Report: https://docs.n8n.io/changelog/v30-migration-tool
- Docker Hub tags (digests read from the registry API, 1 Dec 2026): https://hub.docker.com/r/n8nio/n8n/tags
