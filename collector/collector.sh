#!/usr/bin/env bash
# Senses: read the computer's numbers, choose the camel's mood and save them in
# data/current.env and data/history.csv. run.sh repeats this every 5 seconds.
set -Eeuo pipefail
source "$(dirname "$0")/../lib/common.sh"

# CPU use in %: /proc/stat counts CPU time since boot, so we compare it with the
# numbers we saved last time in data/cpu.previous ("0 0" the first time)
read -r total idle < <(awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8+$9, $5+$6}' /proc/stat)
read -r old_total old_idle < <(cat "$DATA/cpu.previous" 2>/dev/null || echo "0 0")
echo "$total $idle" > "$DATA/cpu.previous"
cpu=0
if (( total > old_total && idle >= old_idle )); then   # not after a reboot (the counters start again)
  cpu=$(( 100 * ((total - old_total) - (idle - old_idle)) / (total - old_total) ))
fi

# RAM: used = total - available, in % and in GB
read -r ram ram_used_gb ram_total_gb < <(awk '/^MemTotal:/ {t = $2} /^MemAvailable:/ {a = $2}
  END {printf "%d %.2f %.2f\n", (t - a) * 100 / t, (t - a) / 1048576, t / 1048576}' /proc/meminfo)
disk_used="$(df -P "$ROOT" | awk 'NR == 2 {print $5 + 0}')"
disk_free=$(( 100 - disk_used ))
load="$(cut -d' ' -f1 /proc/loadavg)"
processes="$(ps -e --no-headers | wc -l)"   # our extra metric
# Network: bytes received (rx) and sent (tx) by all network cards except lo
read -r rx tx < <(awk -F: 'NR > 2 && $1 !~ /^ *lo$/ {split($2, n, " "); rx += n[1]; tx += n[9]}
  END {printf "%.0f %.0f\n", rx, tx}' /proc/net/dev)
# CPU temperature: the hottest value from "sensors", or N/A (a VM has no sensor)
temp="$(sensors 2>/dev/null | grep -E '^(Package id|Core|Tctl|Tdie|CPU)' \
  | grep -oE ':[[:space:]]+\+?[0-9.]+' | grep -oE '[0-9.]+' | sort -n | tail -n 1 || true)"
temp="${temp:-N/A}"

# GPU (shown on the dashboard only): an NVIDIA card, read with nvidia-smi
gpu="$(nvidia-smi --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total \
  --format=csv,noheader,nounits 2>/dev/null | head -n 1 || true)"
if [[ -n "$gpu" ]]; then
  IFS=',' read -r gpu_name gpu_util gpu_temp gpu_used gpu_total <<< "${gpu//, /,}"
  gpu_vendor=NVIDIA
  gpu_source=nvidia-smi
  gpu_util="$gpu_util%"
  gpu_temp="$gpu_temp°C"
  gpu_used="$gpu_used MiB"
  gpu_total="$gpu_total MiB"
fi

# Mood: the first rule that matches wins, so Scared is the most important.
# Feverish uses the CPU temperature, or our extra metric (processes) in a VM.
old_mood="$(read_value "$DATA/current.env" mood happy)"
mood=happy
if [[ "$(read_value "$DATA/guard.env" status OK)" == WARNING ]]; then mood=scared
elif ge "$temp" 80 || (( processes >= 700 )); then mood=feverish
elif (( disk_free < 10 )); then mood=hungry
elif (( cpu >= 70 )) || ge "$load" 2; then mood=tired
elif [[ "$(read_value "$DATA/prediction.env" mood happy)" == worried ]]; then mood=worried
elif [[ "$(read_value "$DATA/sleep.env" sleeping false)" == true ]]; then mood=sleeping
fi

# Threshold alert: one line when the mood changes, not one line every 5 seconds
if [[ "$mood" != "$old_mood" ]]; then
  case "$mood" in
    tired) append_alert "ALERT: CPU or load is above the limit (CPU ${cpu}%, load ${load})." ;;
    hungry) append_alert "ALERT: Free disk space is below the limit (${disk_free}% free)." ;;
    feverish) append_alert "ALERT: Temperature or processes above the limit (CPU ${temp}, ${processes} processes)." ;;
  esac
fi

# Save the snapshot. ${x:-N/A} means: the value of x, or N/A when there is none.
write_atomic "$DATA/current.env" <<END
timestamp=$(date '+%F %T')
cpu=$cpu%
ram=$ram%
ram_used_gb=$ram_used_gb
ram_total_gb=$ram_total_gb
disk_free=$disk_free%
disk_used=$disk_used%
load=$load
processes=$processes
network_rx_bytes=$rx
network_tx_bytes=$tx
temperature=$temp
mood=$mood
gpu_name=${gpu_name:-Not detected}
gpu_vendor=${gpu_vendor:-Unknown}
gpu_util=${gpu_util:-N/A}
gpu_temperature=${gpu_temp:-N/A}
gpu_memory_used=${gpu_used:-N/A}
gpu_memory_total=${gpu_total:-N/A}
gpu_source=${gpu_source:-none}
END

# History: one CSV line per sample. Keep 8640 samples (12 hours): delete the oldest.
history="$DATA/history.csv"
if [[ ! -s "$history" ]]; then
  echo "epoch,timestamp,cpu,ram,disk_free,load,processes,temperature,gpu_vendor,gpu_util" > "$history"
fi
echo "$(date +%s),\"$(date '+%F %T')\",$cpu,$ram,$disk_free,$load,$processes,$temp,${gpu_vendor:-Unknown},\"${gpu_util:-N/A}\"" >> "$history"
if (( $(wc -l < "$history") > 8641 )); then
  sed -i 2d "$history"
fi
