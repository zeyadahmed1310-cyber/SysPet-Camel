#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

now=$(date +%s)
out=web/report.html

[[ -r data/history.csv ]] || { echo "Run SysPet first."; exit 1; }

mkdir -p web
tmp=$(mktemp web/.report.XXXXXX)
trap 'rm -f "$tmp"' EXIT

awk -F, -v now="$now" '
BEGIN {
 print "<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>SysPet Camel Report</title>"
 print "<style>body{font:16px Arial;background:#101b30;color:white;margin:30px}table{border-collapse:collapse;width:100%}th,td{border:1px solid #526482;padding:8px;text-align:left}th{background:#263c61}</style></head><body>"
 print "<h1>SysPet Camel - Last Hour Report</h1>"
}
NR>1 && $1 ~ /^[0-9]+$/ && $1>=now-3600 && $1<=now &&
$3 ~ /^[0-9]+([.][0-9]+)?$/ && $4 ~ /^[0-9]+([.][0-9]+)?$/ &&
$5 ~ /^[0-9]+([.][0-9]+)?$/ {
 count++; cpu+=$3; ram+=$4
 if ($3>peak) peak=$3
 rows[count]=sprintf("<tr><td>%s</td><td>%s%%</td><td>%s%%</td><td>%s%%</td></tr>",strftime("%H:%M:%S",$1),$3,$4,$5)
}
END {
 if (count>0) {
  printf "<p>Samples: %d | Average CPU: %.1f%% | Peak CPU: %.1f%% | Average RAM: %.1f%%</p>\n",count,cpu/count,peak,ram/count
  print "<table><tr><th>Time</th><th>CPU</th><th>RAM</th><th>Disk free</th></tr>"
  for(i=count;i>=1;i--) print rows[i]
  print "</table>"
 } else print "<p>No samples recorded in the last hour.</p>"
 print "</body></html>"
}' data/history.csv > "$tmp"

mv "$tmp" "$out"
echo "Report created: $out"
