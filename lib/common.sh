#!/usr/bin/env bash
# Shared settings and helpers. Every module loads this file with "source".
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATA="$ROOT/data"
mkdir -p "$DATA" "$ROOT/logs"

# log_event LEVEL TEXT: add a line to logs/syspet.log
log_event() {
  echo "[$(date '+%F %T')] [$1] $2" >> "$ROOT/logs/syspet.log"
}

# read_value FILE KEY DEFAULT: print the value of the line KEY=value in FILE, or DEFAULT
read_value() {
  local value
  value="$(grep -m 1 "^$2=" "$1" 2>/dev/null | cut -d= -f2-)" || true
  echo "${value:-${3:-N/A}}"
}

# write_atomic FILE: write FILE.tmp, then rename it (nobody reads a half-written file)
write_atomic() {
  cat > "$1.tmp"
  mv -f "$1.tmp" "$1"
}

# is_number VALUE: true for numbers like 12 or 0.5
is_number() {
  [[ "$1" =~ ^[0-9]+([.][0-9]+)?$ ]]
}

# ge A B: true if A >= B (awk can compare decimals like 0.5, Bash cannot)
ge() {
  awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 >= b + 0) }'
}

# append_alert TEXT: add TEXT with the time to data/alerts.log (not twice in a row)
append_alert() {
  if [[ "$(tail -n 1 "$DATA/alerts.log" 2>/dev/null | cut -d' ' -f3-)" != "$1" ]]; then
    echo "[$(date '+%F %T')] $1" >> "$DATA/alerts.log"
  fi
}
