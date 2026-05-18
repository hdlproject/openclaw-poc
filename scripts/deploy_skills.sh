#!/usr/bin/env bash
set -euo pipefail

INSTANCE="${1:?Usage: ./deploy_skills.sh <INSTANCE_NAME> <ZONE>}"
ZONE="${2:?Usage: ./deploy_skills.sh <INSTANCE_NAME> <ZONE>}"
SKILLS_DIR="$(cd "$(dirname "$0")" && pwd)/../skills"

echo "Deploying skills to ${INSTANCE}..."
gcloud compute ssh "${INSTANCE}" --zone="${ZONE}" -- 'mkdir -p ~/.openclaw/workspace/skills'
gcloud compute scp --recurse \
  "${SKILLS_DIR}"/* \
  "${INSTANCE}":~/.openclaw/workspace/skills/ --zone="${ZONE}"
echo "Done. Ask openclaw to 'refresh skills' to activate them."
