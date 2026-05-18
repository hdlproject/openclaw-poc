#!/usr/bin/env bash
set -euo pipefail

: "${OPENCLAW_GATEWAY_TOKEN:?OPENCLAW_GATEWAY_TOKEN must be set by deploy script}"
: "${ANTHROPIC_AUTH_TOKEN:?ANTHROPIC_AUTH_TOKEN must be set by deploy script}"
: "${ANTHROPIC_BASE_URL:?ANTHROPIC_BASE_URL must be set by deploy script}"

# Clone or pull
if [ -d ~/openclaw/.git ]; then
  echo "Repository already exists, pulling latest..."
  git -C ~/openclaw pull
else
  git clone https://github.com/openclaw/openclaw.git ~/openclaw
fi

cd ~/openclaw

OPENCLAW_IMAGE="ghcr.io/openclaw/openclaw:2026.3.11" \
ANTHROPIC_AUTH_TOKEN="${ANTHROPIC_AUTH_TOKEN}" \
ANTHROPIC_BASE_URL="${ANTHROPIC_BASE_URL}" \
./docker-setup.sh
