#!/usr/bin/env bash
set -euo pipefail

PROXY_URL="${VPN_HTTP_PROXY:-http://127.0.0.1:25345}"

echo "macOS system proxy:"
scutil --proxy
echo

echo "Direct public IP:"
curl -fsS https://ifconfig.me || true
echo
echo

echo "Via Surfshark local HTTP proxy:"
curl -fsS --proxy "$PROXY_URL" https://ifconfig.me || true
echo

