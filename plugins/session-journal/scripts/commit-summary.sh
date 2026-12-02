#!/usr/bin/env bash
# Commit the day's SUMMARY.md locally; push only when asked and a remote exists.
# Usage: commit-summary.sh <worklog-dir> <YYYY-MM-DD> [push]
set -u

dir="${1:?usage: commit-summary.sh <worklog-dir> <YYYY-MM-DD> [push]}"
dir="${dir/#\~/$HOME}"
day="${2:?missing date}"
mode="${3:-}"

if ! [[ "$day" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "invalid date: $day" >&2
  exit 1
fi
if [ ! -d "$dir/.git" ]; then
  echo "$dir is not a git repository, nothing committed (run init-worklog.sh to set one up)"
  exit 0
fi

git -C "$dir" add -A
if git -C "$dir" diff --cached --quiet; then
  echo "nothing to commit"
else
  git -C "$dir" commit -q -m "Daily summary $day" || { echo "commit failed" >&2; exit 1; }
  echo "committed daily summary for $day"
fi

if [ "$mode" = "push" ]; then
  if git -C "$dir" remote get-url origin >/dev/null 2>&1; then
    git -C "$dir" push || { echo "push failed (VPN / credentials?)" >&2; exit 1; }
    echo "pushed to origin"
  else
    echo "no 'origin' remote configured, not pushing"
  fi
fi
