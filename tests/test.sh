#!/usr/bin/env bash
# Project tests: script syntax, one run of every module, the output files and the "Bash only" rules.
set -Eeuo pipefail
cd "$(dirname "$0")/.."

# fail TEXT: print what is wrong and stop the tests
fail() {
  echo "FAIL: $1"
  exit 1
}

for f in *.sh */*.sh; do
  bash -n "$f" || fail "syntax error in $f"
done
echo "PASS syntax: every .sh file"

./run.sh --once > /dev/null
./report.sh
for f in data/current.env data/history.csv data/prediction.env data/sleep.env data/guard.env web/index.html web/report.html; do
  [[ -s "$f" ]] || fail "missing or empty output: $f"
done
echo "PASS output: every module wrote its file"

for key in cpu ram disk_free gpu_name gpu_vendor gpu_util gpu_temperature gpu_memory_used gpu_memory_total mood; do
  grep -q "^$key=" data/current.env || fail "missing field in current.env: $key"
done
grep -qx 'epoch,timestamp,cpu,ram,disk_free,load,processes,temperature,gpu_vendor,gpu_util' data/history.csv || fail "history.csv header"
grep -q 'Last Hour Report' web/report.html || fail "report title"
grep -q 'SysPet.*System Companion' web/index.html || fail "dashboard title"
grep -q 'assets/syspet-camel.png' web/index.html || fail "camel picture"
grep -q 'class="ascii-face"' web/index.html || fail "ASCII face"
echo "PASS output: data formats, report and dashboard"

# Bash only: no browser JavaScript, no Python/JS files, no other runtimes in the scripts
grep -qi '<script' web/index.html && fail "browser JavaScript found"
[[ -n "$(find . -name '*.py' -o -name '*.pyc' -o -name '*.js')" ]] && fail "Python or JavaScript file found"
grep -RliE 'python(3)?|node(js)?|php|docker|javascript' --include='*.sh' --exclude='test.sh' . && fail "non-Bash runtime in a script"
echo "PASS: Bash syntax, module smoke tests, Firefox HTML generation, snapshot/history schemas, and no-JavaScript audit."
