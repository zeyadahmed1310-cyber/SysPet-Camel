# SysPet Camel Team Plan

Owners come from the pull requests on GitHub. Fill in the names that are still blank before submission.

| Work area | Owner |
|---|---|
| Sensors / Collector | __________________ |
| Brain | __________________ |
| Face | __________________ |
| Guard Dog | Zeyad (`zeyadahmed1310-cyber`) |
| Sleep | Youssef (`youssefmourad11`) |
| Last Hour Report | Zeyad (`zeyadahmed1310-cyber`) |
| Evidence (each member adds their own stress diary) | Zeyad (`zeyadahmed1310-cyber`) collects them |

## Merged pull requests

| PR | Branch | Author | Change |
|---|---|---|---|
| #1 | `guard` | `zeyadahmed1310-cyber` | Show Guard Dog check results in the terminal |
| #2 | `sleep` | `youssefmourad11` | Configurable Sleep thresholds, reason field, sleep/wake log lines |
| #3 | `evidence` | `zeyadahmed1310-cyber` | Three bug stories |
| #4 | `report` | `zeyadahmed1310-cyber` | Last Hour Report |

## Integration
All modules are Bash scripts. `run.sh` is the single launcher and shared state is stored under `data/`. Each part is merged into `main` through a pull request that another member reviews.
