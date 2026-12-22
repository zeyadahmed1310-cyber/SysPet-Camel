#!/usr/bin/env bash
# Face: build the dashboard page web/index.html from the data files using Bash only.
set -Eeuo pipefail
source "$(dirname "$0")/../lib/common.sh"

# html_escape: turn < > & " ' into safe HTML text (the face (>_<) needs this)
html_escape() {
  sed -e 's/\&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' -e "s/'/\&#39;/g"
}

# show FILE KEY DEFAULT: one value from data/FILE.env, made safe for HTML
show() {
  read_value "$DATA/$1.env" "$2" "${3:-N/A}" | html_escape
}

# bar KEY: the whole number in a value like "37.5%" (0 for N/A), for the CSS bar width
bar() {
  value="$(read_value "$DATA/current.env" "$1" 0)"
  value="${value%%[^0-9]*}"
  echo "${value:-0}"
}

# For each mood: label, ASCII face and message. Each team member drew at least one face (names in README.md).
mood="$(read_value "$DATA/current.env" mood starting)"
case "$mood" in
  happy)    label=HAPPY;    face='(^_^)';  message="Everything looks good. Your system is feeling great!";;
  tired)    label=TIRED;    face='(-_-)z'; message="Your CPU or system load is high. Consider taking a break.";;
  hungry)   label=HUNGRY;   face='(o_o)~'; message="Disk space is running low. Time to clean up storage.";;
  feverish) label=FEVERISH; face='(>_<)';  message="High temperature or too many processes. Check cooling and running programs.";;
  scared)   label=SCARED;   face='(O_O)!'; message="Guard Dog raised a security warning. Review recent alerts.";;
  worried)  label=WORRIED;  face='(._.)?'; message="Brain detected concerning recent CPU activity.";;
  sleeping) label=SLEEPING; face='(u_u)';  message="Your system has been quiet for at least three minutes.";;
  *)  mood=happy; label=STARTING; face='(...)'; message="Collecting the first system samples...";;
esac
face="$(echo -n "$face" | html_escape)"

temperature="$(show current temperature)"
if [[ "$temperature" != N/A ]]; then
  temperature="$temperature°C"
fi
sleep_status=Awake
if [[ "$(show sleep sleeping false)" == true ]]; then
  sleep_status=Sleeping
fi
alerts="$(tail -n 5 "$DATA/alerts.log" 2>/dev/null | html_escape || true)"   # the PDF asks for the last 5

write_atomic "$ROOT/web/index.html" <<HTML
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="3"><meta name="theme-color" content="#070d1a">
<title>SysPet — Your System Companion</title><link rel="stylesheet" href="/style.css">
</head>
<body class="mood-$mood">
<header class="topbar"><div class="brand"><span>✦</span> SysPet <span class="small">/ Your System Companion</span></div><div class="live">● LIVE · Bash-powered</div></header>
<main class="wrap">
<section class="hero">
  <article class="panel"><h2>🐪 Camel Status</h2><div class="row"><span>Current mood</span><b class="pill">$label</b></div><p>$message</p><div class="legend"><span><i class="dot" style="background:#45e58a"></i>Happy</span><span><i class="dot" style="background:#ffd447"></i>Tired</span><span><i class="dot" style="background:#ff9b35"></i>Hungry</span><span><i class="dot" style="background:#ff525b"></i>Feverish / Scared</span><span><i class="dot" style="background:#c17aff"></i>Worried</span><span><i class="dot" style="background:#62aaff"></i>Sleeping</span></div></article>
  <article class="panel pet-card $mood"><img class="pet-img" src="/assets/syspet-camel.png" alt="SysPet's realistic camel companion"><pre class="ascii-face">$face</pre><div class="mood-name">$label</div><p class="mood-message">$message</p></article>
  <article class="panel"><h2>🖥 System Summary</h2><div class="row"><span>CPU Usage</span><b class="value">$(show current cpu)</b></div><div class="row"><span>Memory</span><b class="value">$(show current ram_used_gb) / $(show current ram_total_gb) GB · $(show current ram)</b></div><div class="row"><span>Disk free</span><b class="value">$(show current disk_free)</b></div><div class="row"><span>Load average</span><b class="value">$(show current load)</b></div><div class="row"><span>Processes</span><b class="value">$(show current processes)</b></div><div class="row"><span>CPU temperature</span><b class="value">$temperature</b></div></article>
</section>
<section class="metrics">
  <article class="panel metric"><div class="metric-head"><span>CPU</span><span>PROCESSOR</span></div><div class="metric-value">$(show current cpu)</div><div class="bar"><i style="--value:$(bar cpu)%;"></i></div></article>
  <article class="panel metric"><div class="metric-head"><span>RAM</span><span>MEMORY</span></div><div class="metric-value">$(show current ram)</div><div class="bar"><i style="--value:$(bar ram)%;"></i></div></article>
  <article class="panel metric"><div class="metric-head"><span>Disk used</span><span>STORAGE</span></div><div class="metric-value">$(show current disk_used)</div><div class="bar"><i style="--value:$(bar disk_used)%;"></i></div></article>
  <article class="panel metric"><div class="metric-head"><span>GPU utilization</span><span>GRAPHICS</span></div><div class="metric-value">$(show current gpu_util)</div><div class="bar"><i style="--value:$(bar gpu_util)%;"></i></div></article>
</section>
<section class="details">
  <article class="panel"><h2>🎮 GPU Information</h2><div class="row"><span>Vendor</span><b class="value">$(show current gpu_vendor)</b></div><div class="row"><span>Model</span><b class="value">$(show current gpu_name)</b></div><div class="row"><span>Utilization</span><b class="value">$(show current gpu_util)</b></div><div class="row"><span>Temperature</span><b class="value">$(show current gpu_temperature)</b></div><div class="row"><span>VRAM used / total</span><b class="value">$(show current gpu_memory_used) / $(show current gpu_memory_total)</b></div><div class="small">Source: $(show current gpu_source)</div></article>
  <article class="panel"><h2>🧠 Brain · 30-minute outlook</h2><div class="row"><span>Prediction</span><b class="pill">$(show prediction mood waiting)</b></div><div class="row"><span>Average CPU (30 min)</span><b class="value">$(show prediction average_cpu)%</b></div><div class="row"><span>Peak CPU (30 min)</span><b class="value">$(show prediction max_cpu)%</b></div><p>$(show prediction reason 'Waiting for sensor history.')</p></article>
  <article class="panel"><h2>🌙 Sleep Monitor</h2><div class="row"><span>Status</span><b class="pill">$sleep_status</b></div><div class="row"><span>Quiet time</span><b class="value">$(show sleep quiet_seconds 0)s</b></div><div class="small">Sleep rule: CPU below 10% and load below 0.5 for 180 seconds.</div></article>
  <article class="panel"><h2>🛡 Guard Dog</h2><div class="row"><span>Status</span><b class="pill">$(show guard status starting)</b></div><div class="row"><span>Last check</span><b class="value">$(show guard last_check starting)</b></div><p>$(show guard message 'Starting security checks.')</p></article>
  <article class="panel"><h2>🚨 Recent Alerts</h2><div class="alerts">${alerts:-No security alerts recorded.}</div></article>
  <article class="panel"><h2>📡 Network & System</h2><div class="row"><span>RX bytes</span><b class="value">$(show current network_rx_bytes)</b></div><div class="row"><span>TX bytes</span><b class="value">$(show current network_tx_bytes)</b></div><div class="row"><span>System load</span><b class="value">$(show current load)</b></div><div class="row"><span>Last update</span><b class="value">$(show current timestamp)</b></div></article>
</section>
<footer class="footer">SysPet Bash Edition · Dashboard HTML is generated by Bash · Auto-refresh every 3 seconds · Updated: $(date '+%F %T')</footer>
</main></body></html>
HTML
