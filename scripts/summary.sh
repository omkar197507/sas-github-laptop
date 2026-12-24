#!/usr/bin/env bash
# Adds a short deployment record to the GitHub run page.
status=${1:-unknown}
active=$(sed -n 's/^release=//p' "${DEPLOY_ROOT:-}/current/VERSION.txt" 2>/dev/null)
{
  echo "### ${DEPLOY_ENV:-unknown}: $status"
  echo "| Item | Value |"
  echo "| --- | --- |"
  echo "| Commit of this run | ${GITHUB_SHA::12} |"
  echo "| Rollback to | ${ROLLBACK_TO:-no} |"
  echo "| Active release now | ${active:-none} |"
  echo "| Started by | ${GITHUB_ACTOR:-unknown} |"
} >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"
