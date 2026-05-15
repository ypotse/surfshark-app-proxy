#!/usr/bin/env bash
set -euo pipefail

PROXY_URL="${VPN_HTTP_PROXY:-http://127.0.0.1:25345}"
CHROME_APP="${CHROME_APP:-/Applications/Google Chrome.app}"
CHROME_PROFILE_DIR="${VPN_CHROME_PROFILE_DIR:-$HOME/Library/Application Support/Surfshark App Proxy/Chrome}"
PROXY_BYPASS_LIST="${VPN_PROXY_BYPASS_LIST:-localhost;127.0.0.1;::1;<local>}"

if [[ ! -d "$CHROME_APP" ]]; then
  echo "Google Chrome app not found: $CHROME_APP"
  exit 1
fi

mkdir -p "$CHROME_PROFILE_DIR"

export HTTP_PROXY="$PROXY_URL"
export HTTPS_PROXY="$PROXY_URL"
export ALL_PROXY="$PROXY_URL"
export WSS_PROXY="$PROXY_URL"
export http_proxy="$PROXY_URL"
export https_proxy="$PROXY_URL"
export all_proxy="$PROXY_URL"
export wss_proxy="$PROXY_URL"
export NO_PROXY="${NO_PROXY:-localhost,127.0.0.1,::1}"
export no_proxy="$NO_PROXY"

chrome_args=(
  --user-data-dir="$CHROME_PROFILE_DIR"
  --proxy-server="$PROXY_URL"
  --proxy-bypass-list="$PROXY_BYPASS_LIST"
  --new-window
)

if [[ $# -eq 0 ]]; then
  chrome_args+=("https://chatgpt.com")
else
  chrome_args+=("$@")
fi

exec open -na "$CHROME_APP" --args "${chrome_args[@]}"