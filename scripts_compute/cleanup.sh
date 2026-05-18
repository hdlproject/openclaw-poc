#!/usr/bin/env bash
set -euo pipefail

echo "=== Disk usage before cleanup ==="
df -h /

echo "=== Stopping and removing openclaw containers ==="
cd ~/openclaw 2>/dev/null && docker compose down --volumes --remove-orphans || true

echo "=== Pruning Docker ==="
docker system prune -af --volumes

echo "=== Removing openclaw directories ==="
rm -rf ~/openclaw ~/.openclaw

echo "=== Removing pnpm store cache ==="
rm -rf ~/.local/share/pnpm/store

echo ""
echo "=== Disk usage after cleanup ==="
df -h /
