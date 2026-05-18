#!/usr/bin/env bash
set -euo pipefail

INSTANCE="${1:?Usage: ./deploy_gateway.sh <INSTANCE_NAME> <ZONE>}"
ZONE="${2:?Usage: ./deploy_gateway.sh <INSTANCE_NAME> <ZONE>}"
SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)/../scripts_compute"

: "${ANTHROPIC_AUTH_TOKEN:?ANTHROPIC_AUTH_TOKEN must be set}"
: "${ANTHROPIC_BASE_URL:?ANTHROPIC_BASE_URL must be set}"

echo "Copying scripts to ${INSTANCE}..."
gcloud compute scp \
  "${SCRIPTS_DIR}/install_docker.sh" \
  "${SCRIPTS_DIR}/install_openclaw.sh" \
  "${SCRIPTS_DIR}/cleanup.sh" \
  "${INSTANCE}":~/ --zone="${ZONE}"

echo "Running install_docker on ${INSTANCE}..."
gcloud compute ssh "${INSTANCE}" --zone="${ZONE}" -- 'bash ~/install_docker.sh'

# Check if token already exists on the remote
GATEWAY_TOKEN=$(gcloud compute ssh "${INSTANCE}" --zone="${ZONE}" -- \
  'grep -s OPENCLAW_GATEWAY_TOKEN ~/openclaw/.env | cut -d= -f2' 2>/dev/null || true)

if [ -n "${GATEWAY_TOKEN}" ]; then
  echo "Token already exists on remote, reusing."
else
  GATEWAY_TOKEN="${OPENCLAW_GATEWAY_TOKEN:-$(openssl rand -hex 32)}"
  echo ""
  echo "=== Secrets (save these!) ==="
  echo "OPENCLAW_GATEWAY_TOKEN=${GATEWAY_TOKEN}"
  echo "============================="
  echo ""
fi

gcloud compute ssh "${INSTANCE}" --zone="${ZONE}" -- "$(cat <<EOF
export OPENCLAW_GATEWAY_TOKEN="${GATEWAY_TOKEN}"
export ANTHROPIC_AUTH_TOKEN="${ANTHROPIC_AUTH_TOKEN}"
export ANTHROPIC_BASE_URL="${ANTHROPIC_BASE_URL}"
bash ~/install_openclaw.sh
EOF
)"
