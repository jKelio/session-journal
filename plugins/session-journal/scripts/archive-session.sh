#!/usr/bin/env bash
# SessionEnd hook: copy the session transcript into the worklog directory
# and commit it locally. Never pushes, never touches the network.
#
# Input (stdin, JSON from Claude Code): session_id, transcript_path, cwd, ...
# Config: CLAUDE_PLUGIN_OPTION_WORKLOG_DIR (plugin option), else WORKLOG_DIR,
#         else ~/claude-worklog.
set -u

warn() { printf 'session-journal: %s\n' "$*" >&2; }

command -v jq >/dev/null 2>&1 || { warn "jq not found, skipping archive"; exit 0; }

dir="${CLAUDE_PLUGIN_OPTION_WORKLOG_DIR:-${WORKLOG_DIR:-$HOME/claude-worklog}}"
dir="${dir/#\~/$HOME}"

input="$(cat)"
session_id="$(jq -r '.session_id // empty' <<<"$input")"
transcript="$(jq -r '.transcript_path // empty' <<<"$input")"
cwd="$(jq -r '.cwd // empty' <<<"$input")"

# session_id becomes part of a file name: accept only a safe charset.
if ! [[ "$session_id" =~ ^[A-Za-z0-9_-]+$ ]]; then
  warn "missing or unsafe session_id, skipping"
  exit 0
fi
if [ -z "$transcript" ] || [ ! -f "$transcript" ]; then
  warn "no transcript file for session $session_id (is cleanupPeriodDays set to 0?), skipping"
  exit 0
fi

project="$(printf '%s' "$(basename "${cwd:-unknown}")" | tr -c 'A-Za-z0-9._-' '_')"
day="$(date +%F)"
target="$dir/$day"

mkdir -p "$target" || { warn "cannot create $target"; exit 0; }
cp -- "$transcript" "$target/${project}-${session_id}.jsonl" || { warn "copy failed"; exit 0; }

# Local commit, only if the worklog directory is a git repository.
if [ -d "$dir/.git" ]; then
  git -C "$dir" add -A >/dev/null 2>&1
  if ! git -C "$dir" diff --cached --quiet 2>/dev/null; then
    git -C "$dir" commit -q -m "Archive session ${project} ${session_id:0:8} ($day)" >/dev/null \
      || warn "commit failed (pre-commit check?), file stays uncommitted in $dir"
  fi
fi

exit 0
