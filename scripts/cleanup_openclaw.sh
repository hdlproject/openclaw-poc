#!/usr/bin/env bash
set -euo pipefail

INSTANCE="${1:?Usage: ./deploy.sh <INSTANCE_NAME> <ZONE>}"
ZONE="${2:?Usage: ./deploy.sh <INSTANCE_NAME> <ZONE>}"
SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)/../scripts_compute"

echo "Copying files to ${INSTANCE}..."
gcloud compute scp \
  "${SCRIPTS_DIR}/cleanup.sh" \
  "${INSTANCE}":~/ --zone="${ZONE}"

echo "Running cleanup script on ${INSTANCE}..."
gcloud compute ssh "${INSTANCE}" --zone="${ZONE}" -- 'bash ~/cleanup.sh'
