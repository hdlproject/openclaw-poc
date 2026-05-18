#!/usr/bin/env bash
set -euo pipefail

docker compose -f ~/openclaw/docker-compose.yml run --rm openclaw-cli devices list
docker compose -f ~/openclaw/docker-compose.yml run --rm openclaw-cli devices approve <request_id>
