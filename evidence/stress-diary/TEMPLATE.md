# Stress diary: <name>

Machine: <CPU, RAM, laptop or VM>, <OS version>. Date: <date>

| Test | Start and end time | Command | Expected mood | Actual mood | CPU / RAM / free disk / load during the test | Screenshot | Pass or fail, notes |
|---|---|---|---|---|---|---|---|
| Disk, 1 GB file | | `fallocate -l 1G big.tmp` | No change | | | `disk-during.png` | |
| Small disk | | `fallocate` on a 200 MB tmpfs | Hungry | | | `hungry.png` | |
| RAM | | `head -c ... > /dev/shm/syspet_ram.tmp` | No change | | | `ram-during.png` | |
| CPU | | `yes`, 3 per core, 120 seconds | Tired | | | `cpu-tired.png` | |

What the Brain predicted after the CPU test: <mood, average, peak, trend>

What surprised me: <one or two sentences>
