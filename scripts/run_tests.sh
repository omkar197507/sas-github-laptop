#!/usr/bin/env bash
# Usage: run_tests.sh [root]   root = code to test (default: this repo; after a deployment: the deployed folder)
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
. scripts/common.sh
need SAS_CMD
root=${1:-$PWD}
export SAS_PROJECT_ROOT; SAS_PROJECT_ROOT=$(native "$root")
read -ra opts <<< "${SAS_OPTS:-}"
mkdir -p logs; failed=0; count=0

for t in tests/test_*.sas; do
  [ -e "$t" ] || fail "No tests found"
  n=$(basename "$t" .sas); log=logs/$n.log; count=$((count+1)); why=""
  rm -f "$log"
  "$SAS_CMD" -sysin "$t" -log "$log" -print "logs/$n.lst" \
             -autoexec "$SAS_PROJECT_ROOT/config/autoexec.sas" ${opts[@]+"${opts[@]}"}
  rc=$?
  # SAS return codes: 0 = clean, 1 = warnings, 2 or more = errors
  if   [ ! -f "$log" ];        then why="SAS wrote no log (exit $rc)"
  elif [ $rc -ge 2 ];          then why="SAS exit code $rc"
  elif sas_log_has_error "$log";   then why="ERROR in log"
  elif ! grep -q '^NOTE: \[TEST COMPLETE\]' "$log"; then why="test stopped before the end"
  elif [ $rc -eq 1 ] && [ "${FAIL_ON_WARNING:-true}" = true ]; then why="SAS warnings"
  elif grep -Eq '^NOTE: (Variable .* is uninitialized|MERGE statement has more than one)' "$log"; then why="risky NOTE in log"
  fi
  if [ -n "$why" ]; then
    failed=$((failed+1)); echo "::error file=$t::$n FAILED: $why"
    [ -f "$log" ] && grep -E '^(ERROR|WARNING)' "$log" | head -20
  else echo "PASS $n"; fi
done
echo "$count test program(s), $failed failed"
[ $failed -eq 0 ]
