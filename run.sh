#!/usr/bin/env bash
# Start SysPet: repeat every module in the background, serve the page with BusyBox
# and open Firefox. Ctrl+C stops everything. "./run.sh --once" runs each module one time.
set -Eeuo pipefail
cd "$(dirname "$0")"
source lib/common.sh

# BusyBox must include the httpd web server (the busybox-static package has it)
if ! grep -qx httpd <<< "$(busybox --list 2>/dev/null)"; then
  echo "BusyBox httpd is missing. Run ./install.sh"
  exit 1
fi

if [[ "${1:-}" == --once ]]; then
  for module in collector/collector.sh brain/brain.sh sleep/sleep.sh guard/guard.sh face/render_dashboard.sh; do
    bash "$module" --once
  done
  exit 0
fi

if grep -q ':8765 ' <<< "$(ss -ltn)"; then
  echo "Port 8765 is busy. Is SysPet already running? Stop it with ./stop.sh"
  exit 1
fi

# every SECONDS SCRIPT: run SCRIPT one time, wait SECONDS, and repeat forever
every() {
  while true; do
    bash "$2" --once > /dev/null || log_event ERROR "$2 failed"
    sleep "$1"
  done
}

# On Ctrl+C or ./stop.sh: stop every background job together with its children.
# "set -m" gives each job its own process group, and "kill -- -PID" stops the whole group.
cleanup() {
  for pid in $(jobs -p); do
    kill -- "-$pid" 2>/dev/null || true
  done
  rm -f "$DATA/syspet.pids"
  echo "SysPet stopped."   # last: if the terminal window was closed, this line fails
}
set -m
trap cleanup EXIT
trap 'exit 0' INT TERM HUP

every "${SYSPET_SAMPLE_SECONDS:-5}" collector/collector.sh &
every 10 brain/brain.sh &
every 5 sleep/sleep.sh &
every 15 guard/guard.sh &
every 2 face/render_dashboard.sh &
busybox httpd -f -p 127.0.0.1:8765 -h web &
echo $$ > "$DATA/syspet.pids"   # ./stop.sh stops run.sh, and cleanup stops the rest

echo "SysPet is running: http://127.0.0.1:8765 (press Ctrl+C to stop)"
if command -v firefox > /dev/null; then
  (firefox --new-window http://127.0.0.1:8765 > /dev/null 2>&1 &)
fi
wait
