#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

export DEBIAN_FRONTEND=noninteractive
$SUDO apt-get update
$SUDO apt-get install -y docker.io git curl iptables-persistent
$SUDO systemctl enable --now docker

REPO_URL="${REPO_URL:-https://github.com/jamalben10/growinse-maps-scraper.git}"
DIR="/opt/growinse-maps-scraper"

if [ -d "$DIR/.git" ]; then
  $SUDO git -C "$DIR" pull --ff-only
else
  $SUDO git clone "$REPO_URL" "$DIR"
fi

if [ -z "${SCRAPER_API_KEY:-}" ]; then
  read -rsp "SCRAPER_API_KEY (long random value): " SCRAPER_API_KEY
  echo
fi

if [ -z "$SCRAPER_API_KEY" ]; then
  echo "SCRAPER_API_KEY is required." >&2
  exit 1
fi

$SUDO docker build -t growinse-maps-scraper "$DIR"
$SUDO docker rm -f growinse-maps-scraper >/dev/null 2>&1 || true
$SUDO docker run -d \
  --name growinse-maps-scraper \
  --restart unless-stopped \
  -p 8080:8080 \
  -e SCRAPER_API_KEY="$SCRAPER_API_KEY" \
  -e SCRAPER_ALLOWED_HOSTS='*' \
  growinse-maps-scraper

if ! $SUDO iptables -C INPUT -p tcp --dport 8080 -j ACCEPT 2>/dev/null; then
  $SUDO iptables -I INPUT 6 -p tcp --dport 8080 -j ACCEPT
fi
$SUDO netfilter-persistent save >/dev/null 2>&1 || true

IP="$(curl -s -m 8 ifconfig.me || true)"
echo
echo "Google Maps Scraper is running."
echo "URL:  http://${IP:-<public-ip>}:8080"
echo "Test: curl http://${IP:-<public-ip>}:8080/api/v1/jobs -H 'X-API-Key: $SCRAPER_API_KEY'"
echo
echo "Add these to AWS Amplify and redeploy:"
echo "GOOGLE_MAPS_SCRAPER_URL=http://${IP:-<public-ip>}:8080"
echo "GOOGLE_MAPS_SCRAPER_API_KEY=$SCRAPER_API_KEY"
