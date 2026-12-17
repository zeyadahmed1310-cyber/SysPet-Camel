# SysPet Camel - Bug Stories

## Bug 1: BusyBox HTTP Server

- Problem: BusyBox did not support the httpd applet.
- Command: bash run.sh
- Expected: The dashboard opens in Firefox.
- Actual: HTTP server could not start.
- Solution: Install busybox-static.
- Result: The dashboard opened successfully.

## Bug 2: Port Conflict

- Problem: Port 8765 was already in use.
- Command: bash run.sh
- Expected: Start the local web server.
- Actual: The new instance could not start.
- Solution: Stop the previous SysPet instance.
- Result: The updated dashboard opened successfully.

## Bug 3: Guard Dog False Warning

- Problem: Guard Dog detected the monitoring command ps as a high-CPU process.
- Expected: Detect unusual CPU activity.
- Actual: An unnecessary security warning appeared.
- Solution: Exclude ps from the high-CPU check.
- Result: An AI-assisted test confirmed that ps was excluded while another high-CPU process still triggered a warning.

These issues were observed during development.
