#!/usr/bin/env bash
# Static checks that need no SAS licence.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
rc=0
report() { # level title matches
  while IFS= read -r m; do [ -n "$m" ] || continue
    f=${m%%:*}; r=${m#*:}; echo "::$1 file=$f,line=${r%%:*}::$2"
  done <<< "$3"
  if [ -n "$3" ] && [ "$1" = error ]; then rc=1; fi
}
scan() { grep -rniE --include='*.sas' "$1" sas tests config 2>/dev/null; }

report error 'Hard-coded password. Use an authdomain.' "$(scan "\b(password|passwd|pwd|pw)[[:space:]]*=[[:space:]]*[\"']?[^&%\"' ;)]")"
report error 'Encoded SAS password. Encoding is not encryption.' "$(scan '\{sas00[0-9]\}')"
report error 'Unresolved merge conflict.' "$(scan '^(<<<<<<<|>>>>>>>)')"
report error 'ENDSAS stops the whole session.' "$(scan '^[[:space:]]*endsas[[:space:]]*;')"
report warning 'Hard-coded Windows path. Use a macro variable.' "$(scan "[\"']([a-z]:[\\\\/]|\\\\\\\\)")"

# Autocall on Linux only finds lower-case file names.
for f in sas/macros/*.sas; do
  b=$(basename "$f" .sas)
  [ "$b" = "$(echo "$b" | tr '[:upper:]' '[:lower:]')" ] || { echo "::error file=$f::Macro file name must be lower case"; rc=1; }
  grep -qiE "%macro[[:space:]]+$b\b" "$f" || { echo "::error file=$f::File must define macro %$b"; rc=1; }
done
[ $rc -eq 0 ] && echo "Lint passed"
exit $rc
