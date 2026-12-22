#!/usr/bin/env bash
# Guard Dog: run 3 security checks one time (run.sh repeats this every 15 seconds).
# If one finds something: status=WARNING, a line in data/alerts.log, and the camel is Scared.
set -Eeuo pipefail
source "$(dirname "$0")/../lib/common.sh"
warning=""

# changed NAME TEXT: true if TEXT is different from last time (saved in data/NAME.baseline).
# The first time there is nothing to compare with, so it only saves TEXT.
changed() {
  local old="$2"
  if [[ -f "$DATA/$1.baseline" ]]; then
    old="$(cat "$DATA/$1.baseline")"
  fi
  echo "$2" > "$DATA/$1.baseline"
  [[ "$2" != "$old" ]]
}

# 1) Changed files: sha256sum gives every .sh file of the project a fingerprint
files="$(cd "$ROOT" && find . -name '*.sh' | sort | xargs sha256sum)"
if changed scripts "$files"; then
  warning="Project shell-script integrity changed since the baseline."
fi

# 2) New listening ports (our own web port 8765 is ignored)
ports="$(ss -lntu | awk 'NR > 1 && $5 !~ /:8765$/ {print $5}' | sort -u)"
if changed ports "$ports" && [[ -z "$warning" ]]; then
  warning="Listening network ports changed."
fi

# 3) Failed logins in the last 20 seconds, from the system journal
fails="$(journalctl -q --facility=auth,authpriv --since=-20s 2>/dev/null \
  | grep -ciE 'failed password|authentication failure' || true)"
if (( fails > 0 )) && [[ -z "$warning" ]]; then
  warning="New failed login attempt found in the authentication log."
fi

status=OK
if [[ -n "$warning" ]]; then
  status=WARNING
  append_alert "WARNING: $warning"
fi
write_atomic "$DATA/guard.env" <<END
status=$status
last_check=$(date '+%F %T')
message=${warning:-No new security warning.}
END
cat "$DATA/guard.env"
