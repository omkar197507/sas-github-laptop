#!/usr/bin/env bash
# Usage: deploy_code.sh <release-id>            deploy this checkout
#        deploy_code.sh <release-id> --rollback re-activate an earlier release
#        deploy_code.sh <release-id> --undo     <release-id> failed its test: go back to the release before it
# Layout: DEPLOY_ROOT/releases/<id> (history) and DEPLOY_ROOT/current (what batch jobs run)
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1
. scripts/common.sh
need DEPLOY_ROOT
id=${1:?release id missing}; mode=${2:-}
[[ $id =~ ^[A-Za-z0-9._-]+$ && $id != .* ]] || fail "Invalid release id"
[ "$DEPLOY_ROOT" != / ] && [ -d "$DEPLOY_ROOT" ] || fail "DEPLOY_ROOT must be an existing folder"
rel=$DEPLOY_ROOT/releases/$id; cur=$DEPLOY_ROOT/current

now=$(sed -n 's/^release=//p' "$cur/VERSION.txt" 2>/dev/null || true)

if [ "$mode" = --undo ]; then
  [ "$now" = "$id" ] || fail "Active release is ${now:-none}, not $id; nothing undone"
  prev=$(cat "$DEPLOY_ROOT/previous_release" 2>/dev/null || true)
  [ -n "$prev" ] && [ -d "$DEPLOY_ROOT/releases/$prev" ] || fail "No earlier release to go back to; $id stays active"
  id=$prev; rel=$DEPLOY_ROOT/releases/$id
elif [ "$mode" = --rollback ]; then
  [ -d "$rel" ] || fail "Release $id not found in $DEPLOY_ROOT/releases"
else
  # Approving an old run must not replace a newer release by accident.
  if [ -n "$now" ] && [ "$now" != "$id" ] && git merge-base --is-ancestor "$id" "$now" 2>/dev/null; then
    fail "Release $id is older than the active release $now. Use the Rollback workflow if this is intended."
  fi
  rm -rf "$rel.tmp"; mkdir -p "$rel.tmp"
  cp -R sas config "$rel.tmp/"
  { echo "release=$id"; echo "built_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"; echo "actor=${GITHUB_ACTOR:-manual}"; } > "$rel.tmp/VERSION.txt"
  rm -rf "$rel"; mv "$rel.tmp" "$rel"
fi

if [ "$mode" != --undo ] && [ -n "$now" ] && [ "$now" != "$id" ]; then echo "$now" > "$DEPLOY_ROOT/previous_release"; fi

# Copy first, then swap, so a failed copy never touches the running version.
rm -rf "$cur.new"; cp -R "$rel" "$cur.new"
rm -rf "$cur.old"; if [ -d "$cur" ]; then mv "$cur" "$cur.old"; fi
if ! mv "$cur.new" "$cur"; then
  if [ -d "$cur.old" ]; then mv "$cur.old" "$cur"; fi
  fail "Swap failed; previous version restored"
fi
echo "Active release in $cur:"; cat "$cur/VERSION.txt"
