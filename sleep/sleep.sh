#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/lib/common.sh"

CPU_THRESHOLD="${SYSPET_SLEEP_CPU_MAX:-10}"
LOAD_THRESHOLD="${SYSPET_SLEEP_LOAD_MAX:-0.5}"
SLEEP_SECONDS="${SYSPET_SLEEP_SECONDS:-180}"

sleep_once() {
  local cpu load now since=0 quiet_seconds=0 sleeping=false prev_sleeping=false reason="active"
  cpu="$(read_value "$DATA/current.env" cpu 100 | tr -d '%')"
  load="$(read_value "$DATA/current.env" load 99)"
  prev_sleeping="$(read_value "$DATA/sleep.env" sleeping false)"
  now="$(date +%s)"

  [[ -r "$DATA/quiet_since" ]] && read -r since < "$DATA/quiet_since" || true
  [[ "$since" =~ ^[0-9]+$ ]] || since=0

  if is_number "$cpu" && is_number "$load" && awk -v c="$cpu" -v l="$load" -v cm="$CPU_THRESHOLD" -v lm="$LOAD_THRESHOLD" 'BEGIN{exit !(c<cm && l<lm)}'; then
    (( since == 0 )) && since="$now"
    quiet_seconds=$(( now - since ))
    if (( quiet_seconds >= SLEEP_SECONDS )); then
      sleeping=true
      reason="idle_for_${quiet_seconds}s"
    else
      reason="cooling_down_${quiet_seconds}s_of_${SLEEP_SECONDS}s"
    fi
  else
    since=0
    quiet_seconds=0
    reason="active_cpu_${cpu}_load_${load}"
  fi

  if [[ "$sleeping" != "$prev_sleeping" ]]; then
    if [[ "$sleeping" == true ]]; then
      log_event INFO "Camel fell asleep (cpu=${cpu}%, load=${load}, quiet=${quiet_seconds}s)"
    else
      log_event INFO "Camel woke up (cpu=${cpu}%, load=${load})"
    fi
  fi

  printf '%s\n' "$since" > "$DATA/quiet_since"
  {
    printf 'sleeping=%s\nquiet_seconds=%s\nthreshold_seconds=%s\nreason=%s\nupdated=%s\n' \
      "$sleeping" "$quiet_seconds" "$SLEEP_SECONDS" "$reason" "$(date '+%F %T')"
  } | write_atomic "$DATA/sleep.env"
}

if [[ "${1:-}" == --once ]]; then sleep_once; exit 0; fi
while true; do sleep_once || log_event ERROR "Sleep detector failed"; sleep 5; done
