#!/usr/bin/env bash
set -euo pipefail

PROXY_URL="${VPN_HTTP_PROXY:-http://127.0.0.1:25345}"
CLAUDE_APP_BIN="${CLAUDE_APP_BIN:-/Applications/Claude.app/Contents/MacOS/Claude}"
PROXY_BYPASS_LIST="${VPN_PROXY_BYPASS_LIST:-localhost;127.0.0.1;::1;<local>}"

if [[ ! -x "$CLAUDE_APP_BIN" ]]; then
  echo "Claude Desktop app binary not found or not executable: $CLAUDE_APP_BIN"
  exit 1
fi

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

if pgrep -x Claude >/dev/null 2>&1; then
  echo "Claude Desktop is already running."
  echo "Quit Claude completely, then launch it with this script so the VPN proxy is applied."
  exit 1
fi

exec "$CLAUDE_APP_BIN" \
  --proxy-server="$PROXY_URL" \
  --proxy-bypass-list="$PROXY_BYPASS_LIST" \
  "$@"
