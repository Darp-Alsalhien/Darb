# livingpath-test stack

A throwaway copy of the backend with fictional data. API: `http://localhost:18089`,
PostgreSQL: `127.0.0.1:15433`. It shares nothing with the live `darb-*` containers.

Run from the repository root:

```bash
C="docker compose -p livingpath-test -f orchestration/living-path/stack/compose.yml --env-file orchestration/living-path/stack/.env"

nice -n 10 $C up -d --build                  # start (rebuilds after backend changes)
curl http://localhost:18089/api/v1/health    # wait for {"status":"UP"}
node orchestration/living-path/stack/seed.mjs   # seed; a second run changes nothing
$C logs -f backend
$C stop                                      # stop, keeping the data

orchestration/living-path/stack/reset.sh     # wipe this stack's data and restart
node orchestration/living-path/stack/seed.mjs   # ...then seed again
```

First time on a new checkout, create `.env` in this folder:
`echo "JWT_SECRET=$(openssl rand -base64 48)" > orchestration/living-path/stack/.env`

## Web app

```bash
cd frontend && VITE_API_URL=http://localhost:18089 npm run dev
```

Allowed origins: `http://localhost` ports 3000, 4173, 4175, 4176, 4177, 5555.

## Accounts

`accounts.json` (written by the seed, git-ignored) lists logins and IDs.

"This week" is fixed at seed time. From the next Monday (mosque time) the weekly ranking is
empty, so reset and seed again.
