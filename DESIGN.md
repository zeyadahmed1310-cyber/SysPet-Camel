# SysPet Camel Design — Firefox / Bash Edition

## Architecture
`run.sh` repeats every module with one function, `every SECONDS SCRIPT`: Collector and Sleep every 5 seconds, Brain every 10, Guard Dog every 15 and the dashboard renderer every 2. Each module does one pass and stops. `run.sh` also starts the BusyBox HTTP server. With `set -m` every background job gets its own process group, so Ctrl+C, `./stop.sh` or closing the terminal stops each loop together with the module or `sleep` it is running. All monitoring and application logic is Bash. The Firefox page is static HTML/CSS generated from current state files by Bash and refreshed with an HTML meta refresh; no JavaScript is used.

## Module communication
Modules exchange state through plain-text files in `data/` and CSV/log files. `face/render_dashboard.sh` reads those files and writes `web/index.html` atomically.

## Log format
`data/history.csv` is CSV with a header. One line is added every 5 seconds (`SYSPET_SAMPLE_SECONDS`, or the number in `run.sh`, changes the interval):

`epoch,timestamp,cpu,ram,disk_free,load,processes,temperature,gpu_vendor,gpu_util`

CPU, RAM and free disk are whole percentages. The file keeps the newest 8640 samples, about 12 hours: after that the oldest line is deleted. We use CSV because `awk -F,` can read it directly in the Brain and in the report.

`data/alerts.log` has one line per alert: `[date time] ALERT: ...` when a threshold is crossed and `[date time] WARNING: ...` from Guard Dog.

`data/sleep.env` holds `sleeping`, `quiet_seconds`, `threshold_seconds`, `reason` and `updated`. The Sleep detector also writes `Camel fell asleep` and `Camel woke up` lines to `logs/syspet.log`.

## Mood priority and thresholds
1. Scared — Guard Dog warning
2. Feverish — CPU temperature >= 80°C, or 400 or more processes (our extra metric)
3. Hungry — disk free < 10%
4. Tired — CPU >= 70% or load >= 2
5. Worried — recent CPU average >= 65%, peak >= 90%, or upward trend >= 25 percentage points
6. Sleeping — CPU < 10% and load < 0.5 for 180 seconds (defaults; set with `SYSPET_SLEEP_CPU_MAX`, `SYSPET_SLEEP_LOAD_MAX` and `SYSPET_SLEEP_SECONDS`)
7. Happy — none of the above

### Why these thresholds
The numbers above are starter values from the original project. Fill in the measured column from `evidence/stress-diary/` and change a threshold if the measurements do not support it.

| Threshold | Measured on our machines | Keep or change, and why |
|---|---|---|
| Tired: CPU >= 70% or load >= 2 | TODO(team): idle CPU ...%, CPU under stress ...% | TODO(team) |
| Hungry: free disk < 10% | TODO(team): normal free disk ...% | TODO(team) |
| Feverish: CPU >= 80°C, or processes >= 400 | TODO(team): idle ...°C, under stress ...°C, or N/A in a VM; normal process count ... | TODO(team) |
| Sleeping: CPU < 10% and load < 0.5 for 180 s | TODO(team): idle CPU ...%, idle load ... | TODO(team) |

## Personality
- Creature: a camel. Name: TODO(team).
- The way it talks: short, calm sentences that say what is wrong and what to do, one for each mood.
- Habit: it falls asleep after three quiet minutes.

## Extra metric
The process count (`ps -e`). The PDF asks for an extra metric because a VM has no CPU temperature sensor. At 400 or more processes the camel becomes Feverish. 400 is a starter value: compare it with the normal count on your machine (`ps -e --no-headers | wc -l`). The count is saved in every history line.

## Report style
`report.sh` writes one dark HTML page styled with CSS: a summary line (samples, average CPU, peak CPU, average RAM) above a table of time, CPU, RAM and free disk, newest first.

## GPU
- NVIDIA: `nvidia-smi` query for name, utilization, temperature and VRAM.
- Missing metrics are displayed as `N/A` rather than invented.

## Browser delivery
BusyBox `httpd` serves the local `web/` folder on `127.0.0.1:8765`. Bash updates the HTML every two seconds; the browser reloads every three seconds. The local server is not bound to external network interfaces.

## Limitations
Temperature and GPU counters depend on hardware, kernel, drivers, permissions and VM passthrough. The dashboard is an academic/local monitoring display, not an endpoint security product.
