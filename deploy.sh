#!/usr/bin/env bash
# Pull the latest code and restart the stack. Run on the server from any folder.
# Migrations and collectstatic run on their own when the web container starts
# (see entrypoint.prod.sh).
set -o errexit -o nounset -o pipefail

cd "$(dirname "$0")"

# Compose v2 is "docker compose", v1 is "docker-compose"
if docker compose version >/dev/null 2>&1; then
    compose() { docker compose "$@"; }
else
    compose() { docker-compose "$@"; }
fi

git pull --ff-only
compose pull db frontend-proxy
compose up -d --build
docker image prune -f   # drop the old, now untagged web images

compose ps
