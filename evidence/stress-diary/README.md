# Stress Diary

For each test, record:
- Date and machine/OS
- Workload used (idle, CPU load, memory load, disk pressure)
- Expected mood
- Actual mood
- CPU/RAM/disk/temperature values
- Screenshot or terminal output
- Pass/fail and notes

Do not intentionally fill a production disk or overheat hardware. Use safe, short tests.

## Files for each member

Make one folder per member: `evidence/stress-diary/<name>/`. Use only results from your own computer.

- `diary.md`, filled in from `TEMPLATE.md`
- Text output before, during and after each test: `disk.txt`, `hungry.txt`, `ram.txt`, `cpu.txt`
- Matching history lines: `disk-history.csv`, `hungry-history.csv`, `ram-history.csv`, `cpu-history.csv`
- Screenshots that show the dashboard mood, the username and the hostname: `disk-during.png`, `hungry.png`, `ram-during.png`, `cpu-tired.png`

Hungry is tested on a 200 MB temporary disk, so the real disk is never filled. RAM has no mood of its own, so "mood did not change" is a correct result for that test.
