#!/usr/bin/env bash
# Run ONCE on a fresh Ubuntu 24.04 droplet, as root:
#   bash provision.sh
set -euo pipefail

apt-get update
apt-get install -y nginx certbot python3-certbot-nginx ufw

mkdir -p /var/www/baobabonsea
chown -R www-data:www-data /var/www/baobabonsea

ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw --force enable

rm -f /etc/nginx/sites-enabled/default
ln -sf /etc/nginx/sites-available/baobabonsea /etc/nginx/sites-enabled/baobabonsea

nginx -t && systemctl reload nginx
echo "Provisioned. Now run deploy.sh from your Mac, then:"
echo "  certbot --nginx -d baobabonsea.co.za -d www.baobabonsea.co.za"
