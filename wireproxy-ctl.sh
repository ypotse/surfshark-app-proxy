#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./wireproxy-ctl.sh [status|stop|force-stop]

  status      Show whether wireproxy is running.
  stop        Send SIGTERM to wireproxy.
  force-stop  Send SIGKILL to wireproxy if it is stuck.
EOF
}

get_wireproxy_pids() {
  pgrep -x wireproxy 2>/dev/null || true
}

print_wireproxy_processes() {
  local pids pid_csv

  pids="$(get_wireproxy_pids)"
  if [[ -z "$pids" ]]; then
    return 1
  fi

  pid_csv="$(printf '%s\n' "$pids" | paste -sd, -)"
  ps -o pid=,ppid=,command= -p "$pid_csv"
}

show_status() {
  if ! print_wireproxy_processes; then
    echo "wireproxy is not running."
    return 0
  fi

  echo "wireproxy is running:"
  print_wireproxy_processes
}

stop_wireproxy() {
  local signal_name="$1"
  local signal_flag="$2"

  if ! print_wireproxy_processes >/dev/null; then
    echo "wireproxy is not running."
    return 0
  fi

  echo "Sending ${signal_name} to wireproxy:"
  print_wireproxy_processes
  pkill "$signal_flag" -x wireproxy

  if print_wireproxy_processes >/dev/null; then
    echo "wireproxy is still running:"
    print_wireproxy_processes
    return 1
  fi

  echo "wireproxy stopped."
}

command="${1:-status}"

if [[ $# -gt 1 ]]; then
  usage
  exit 1
fi

case "$command" in
  status|check)
    show_status
    ;;
  stop|kill)
    stop_wireproxy SIGTERM -TERM
    ;;
  force-stop|force-kill)
    stop_wireproxy SIGKILL -KILL
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac