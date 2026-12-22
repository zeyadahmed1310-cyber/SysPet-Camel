#!/usr/bin/env bash
# Install the programs SysPet needs (one time). busybox-static includes the httpd web server.
set -Eeuo pipefail
sudo apt update
sudo apt install -y busybox-static lm-sensors procps iproute2 gawk
echo 'Done. Start SysPet with ./run.sh'
