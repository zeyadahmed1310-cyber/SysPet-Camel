#!/usr/bin/env bash
# Stop SysPet that was started with ./run.sh in another terminal.
cd "$(dirname "$0")" || exit 1
if [[ -f data/syspet.pids ]]; then
  xargs kill < data/syspet.pids 2>/dev/null
  echo "Stop signal sent to SysPet services."
else
  echo "SysPet is not running (no data/syspet.pids file)."
fi
