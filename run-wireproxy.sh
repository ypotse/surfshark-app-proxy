#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

WG_CONFIG="${VPN_WG_CONFIG:-$PWD/surfshark.conf}"
WIREPROXY_CONFIG="$PWD/wireproxy.conf"

if [[ ! -f "$WG_CONFIG" ]]; then
  echo "Missing WireGuard config: $WG_CONFIG"
  echo "Download a Surfshark WireGuard config and either:"
  echo "  1. save it here as $PWD/surfshark.conf"
  echo "  2. or run VPN_WG_CONFIG=/path/to/your.conf ./run-wireproxy.sh"
  exit 1
fi

if grep -q '<insert_' "$WG_CONFIG"; then
  echo "WireGuard config still contains placeholder values: $WG_CONFIG"
  echo "Download the real Surfshark manual setup config, or replace the placeholders first."
  exit 1
fi

if [[ -x ./bin/wireproxy ]]; then
  WIREPROXY="./bin/wireproxy"
elif command -v wireproxy >/dev/null 2>&1; then
  WIREPROXY="$(command -v wireproxy)"
else
  echo "wireproxy not found."
  echo "Place the wireproxy executable at ./bin/wireproxy or install it on PATH."
  exit 1
fi

if [[ "$WG_CONFIG" == "$PWD/surfshark.conf" ]]; then
  exec "$WIREPROXY" -c "$WIREPROXY_CONFIG"
fi

TMP_CONFIG="${TMPDIR:-/tmp}/wireproxy.$$.conf"
trap 'rm -f "$TMP_CONFIG"' EXIT

{
  printf 'WGConfig = %s\n\n' "$WG_CONFIG"
  tail -n +2 "$WIREPROXY_CONFIG"
} > "$TMP_CONFIG"

exec "$WIREPROXY" -c "$TMP_CONFIG"
