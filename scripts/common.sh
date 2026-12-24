#!/usr/bin/env bash
# Shared helpers. Works in bash on Linux; intended for Git Bash on Windows too.
export MSYS_NO_PATHCONV=1   # stop Git Bash rewriting SAS arguments such as "-target /"

fail() { echo "::error::$*"; exit 1; }

need() { local v; for v in "$@"; do [ -n "${!v:-}" ] || fail "Variable $v is not set. See README, step 5."; done; }

# Path in the form a native Windows program accepts; unchanged on Linux.
native() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }

# SAS log: real errors start in column 1, so echoed source such as "12  %put ERROR: x" is not counted.
sas_log_has_error() { grep -Eq '^ERROR( [0-9]+-[0-9]+)?:' "$1"; }

# ImportPackage and DeployJobs logs carry a timestamp before the level.
tool_log_has_error() { grep -Eq '(^|[[:space:]])ERROR([[:space:]]+-|:)' "$1"; }
