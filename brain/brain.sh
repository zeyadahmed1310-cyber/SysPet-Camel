#!/usr/bin/env bash
# Brain: look at the CPU in the last 30 minutes of data/history.csv, predict if the
# computer will be busy soon, and print the prediction with its reason.
set -Eeuo pipefail
source "$(dirname "$0")/../lib/common.sh"

# awk reads the CPU column ($3) of the last 30 minutes: average, peak, samples, trend
since=$(( $(date +%s) - 1800 ))
read -r avg max count trend < <(awk -F, -v since="$since" '
  NR > 1 && $1 >= since && $3 ~ /^[0-9.]+$/ {
    n++
    sum += $3
    if (n == 1) first = $3
    if ($3 > max) max = $3
    last = $3
  }
  END {
    if (n == 0) print "0 0 0 0"
    else printf "%.1f %.1f %d %.1f\n", sum / n, max, n, last - first
  }' "$DATA/history.csv" 2>/dev/null || echo "0 0 0 0")

mood=happy
reason="Recent CPU activity is stable."
if (( count < 5 )); then
  reason="Waiting for at least five valid sensor samples."
elif ge "$avg" 65 || ge "$max" 90 || ge "$trend" 25; then
  mood=worried
  reason="Recent CPU average, peak, or upward trend indicates possible high load in the next 30 minutes."
fi

write_atomic "$DATA/prediction.env" <<END
mood=$mood
reason=$reason
samples=$count
average_cpu=$avg
max_cpu=$max
trend_cpu=$trend
updated=$(date '+%F %T')
END
cat "$DATA/prediction.env"
