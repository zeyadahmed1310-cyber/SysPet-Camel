#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "$(uname -s)" != Linux ]]; then echo 'SysPet requires Ubuntu/Linux.'; exit 1; fi
sudo apt update
sudo apt install -y bash busybox-static lm-sensors procps coreutils util-linux iproute2 gawk grep sed findutils diffutils pciutils
if ! grep -qx httpd <<< "$(busybox --list)"; then
  echo 'The installed BusyBox package does not include the httpd applet.'
  echo 'Try: sudo apt install busybox-static'
  exit 1
fi
echo 'Dependencies installed. NVIDIA live data requires a working NVIDIA driver and nvidia-smi.'
echo 'AMD live data requires the amdgpu driver and exported DRM sysfs counters.'
