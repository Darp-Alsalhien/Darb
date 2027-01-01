#!/usr/bin/env bash
# Wipes and restarts ONLY the livingpath-test project and its own volume. Run seed.mjs afterwards.
set -euo pipefail
cd "$(dirname "$0")"
compose=(docker compose -p livingpath-test -f compose.yml --env-file .env)

"${compose[@]}" down
if docker volume inspect livingpath-test-pgdata >/dev/null 2>&1; then
  docker volume rm livingpath-test-pgdata
fi
rm -f accounts.json
nice -n 10 "${compose[@]}" up -d --build

for _ in $(seq 1 90); do
  if curl -fsS http://localhost:18089/api/v1/health >/dev/null 2>&1; then
    echo "Backend is up. Seed with: node $(pwd)/seed.mjs"
    exit 0
  fi
  sleep 2
done
echo "Backend did not become healthy; see: ${compose[*]} logs backend" >&2
exit 1
