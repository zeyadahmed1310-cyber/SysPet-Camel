# SysPet Camel - Bug Stories

## Bug 1: BusyBox HTTP Server

- Problem: BusyBox did not support the httpd applet.
- Command: bash run.sh
- Expected: The dashboard opens in Firefox.
- Actual: HTTP server could not start.
- Solution: Install busybox-static.
- Result: The dashboard opened successfully.
- What we thought at first: TODO(team)
- What it really was: TODO(team): check with `busybox --list | grep -x httpd` on the old package. `run.sh` could also print this message at random, because `grep -q` closed the pipe early while `pipefail` was on. That check was fixed on 17 December.
- Screenshot: TODO(team)

## Bug 2: Port Conflict

- Problem: Port 8765 was already in use.
- Command: bash run.sh
- Expected: Start the local web server.
- Actual: The new instance could not start.
- Solution: Stop the previous SysPet instance.
- Result: The updated dashboard opened successfully.
- What we thought at first: TODO(team)
- What it really was: Only one program can listen on 127.0.0.1:8765. The first SysPet was still running, so `run.sh` stopped with "Port 8765 is already in use".
- Screenshot: TODO(team)

## Bug 3: Guard Dog False Warning

- Problem: Guard Dog detected the monitoring command ps as a high-CPU process.
- Expected: Detect unusual CPU activity.
- Actual: An unnecessary security warning appeared.
- Solution: Exclude ps from the high-CPU check.
- Result: An AI-assisted test confirmed that ps was excluded while another high-CPU process still triggered a warning.
- What we thought at first: TODO(team)
- What it really was: `ps` reports CPU time divided by running time. `ps` itself had only just started, so its own percentage looked very high for a moment.
- Screenshot: TODO(team)

These issues were observed during development.
