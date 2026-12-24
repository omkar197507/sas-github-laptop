#!/usr/bin/env bash
# Prints each log as a collapsible section in the GitHub run.
cd "$(dirname "$0")/.." || exit 1
for f in logs/*.log logs/*.lst; do
  [ -f "$f" ] || continue
  echo "::group::$f"; sed 's/^::/ ::/' "$f"; echo; echo "::endgroup::"
done
