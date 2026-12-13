# AI Use Log - SysPet Camel

Record actual AI assistance honestly before submission.

| Date | Task / prompt | What was kept | What was changed | How it was tested |
|---|---|---|---|---|
| 2026-12-10 | Integrate the SysPet monitoring modules and create a Firefox dashboard while keeping application logic Bash-only | Bash Sensors, Brain, Sleep and Guard Dog modules; Bash-generated HTML dashboard; CSS-only presentation; local BusyBox HTTP server | Added a generated mascot asset, mood-dependent styling, Firefox auto-refresh, Ubuntu installer, stop helper and dashboard smoke tests | Bash syntax and module smoke tests passed; local HTTP page and PNG asset returned HTTP 200; stop helper shut down the local services. NVIDIA/AMD telemetry still requires validation on the target hardware. |
| 2026-12-12 | Customize the SysPet Camel mascot while preserving existing monitoring behavior | Original Bash monitoring modules, thresholds, CSS mood effects, launch and stop scripts | Generated transparent camel image; updated dashboard asset references, labels, README and corresponding test; reset shell-script integrity snapshots after intentional edits | All 12 Bash syntax checks and module smoke tests passed; generated HTML references the camel asset. |
| 2026-12-13 | Improve system monitoring and fix errors | Bash logic and monitoring architecture | Improved temperature detection, network readings, security alerts and CPU history filtering | Tested on Kali Linux and Firefox. GPU telemetry requires further validation. |

SysPet Camel is adapted from the existing SysPet codebase.
