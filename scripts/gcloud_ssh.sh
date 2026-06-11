#!/usr/bin/env bash
set -euo pipefail

ssh() {
  gcloud config set project cellular-line-490018-f9
  gcloud compute ssh openclaw-gateway --zone=asia-southeast1-a
}

get_ssh_config() {
  gcloud compute config-ssh --project=cellular-line-490018-f9
}

deploy(){
  ./scripts/deploy_gateway.sh openclaw-gateway asia-southeast1-a
}

deploy_skill(){
  ./scripts/deploy_skills.sh openclaw-gateway asia-southeast1-a
}

cleanup(){
  ./scripts/cleanup_openclaw.sh openclaw-gateway asia-southeast1-a
}

dashboard(){
  echo "Opening tunnel to dashboard on http://127.0.0.1:18789 (Ctrl+C to close)..."
  gcloud compute ssh openclaw-gateway --zone=asia-southeast1-a \
    -- -L 18789:127.0.0.1:18789 -N
}

get_gateway_token(){
  gcloud compute ssh openclaw-gateway --zone=asia-southeast1-a -- \
      'grep OPENCLAW_GATEWAY_TOKEN ~/openclaw/.env | cut -d= -f2'
}
