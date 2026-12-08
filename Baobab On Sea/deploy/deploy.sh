#!/usr/bin/env bash
# Push the site from this folder to the droplet.
#   ./deploy.sh 123.45.67.89
set -euo pipefail

DROPLET_IP="${1:-}"
SSH_USER="${SSH_USER:-root}"
if [ -z "$DROPLET_IP" ]; then
  echo "Usage: ./deploy.sh <droplet-ip>"; exit 1
fi

HERE="$(cd "$(dirname "$0")" && pwd)"

echo "→ Uploading nginx config"
scp "$HERE/nginx-baobabonsea.conf" "$SSH_USER@$DROPLET_IP:/etc/nginx/sites-available/baobabonsea"
scp "$HERE/provision.sh" "$SSH_USER@$DROPLET_IP:/root/provision.sh"

echo "→ Uploading site files"
rsync -avz --delete \
  --exclude 'deploy.sh' --exclude 'provision.sh' --exclude 'nginx-baobabonsea.conf' --exclude '.DS_Store' \
  "$HERE/" "$SSH_USER@$DROPLET_IP:/var/www/baobabonsea/"

echo "→ Reloading nginx"
ssh "$SSH_USER@$DROPLET_IP" 'chown -R www-data:www-data /var/www/baobabonsea && nginx -t && systemctl reload nginx'

echo "✓ Live at http://$DROPLET_IP"
