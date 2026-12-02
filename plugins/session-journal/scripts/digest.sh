#!/usr/bin/env bash
# Print a compact, readable digest of all archived sessions of one day.
# Usage: digest.sh <worklog-dir> [YYYY-MM-DD]
#
# Only text of user and assistant messages is kept (no tool calls/results,
# no subagent traffic). Messages are filtered by their local date, so a
# resumed session does not drag older days into today's digest.
set -u

dir="${1:?usage: digest.sh <worklog-dir> [YYYY-MM-DD]}"
dir="${dir/#\~/$HOME}"
day="${2:-$(date +%F)}"

if ! [[ "$day" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "invalid date: $day (expected YYYY-MM-DD)" >&2
  exit 1
fi
command -v jq >/dev/null 2>&1 || { echo "jq not found" >&2; exit 1; }

shopt -s nullglob
files=("$dir/$day"/*.jsonl)
if [ "${#files[@]}" -eq 0 ]; then
  echo "No archived sessions for $day in $dir"
  exit 0
fi

filter='
def txt:
  if type == "string" then .
  elif type == "array" then [.[]? | select(.type == "text") | .text] | join("\n")
  else "" end;
fromjson?
| select(type == "object" and (.type == "user" or .type == "assistant"))
| select((.isSidechain // false) | not)
| select((.isMeta // false) | not)
| ((.timestamp // "")
   | if length >= 19
     then (sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601 | localtime | strftime("%Y-%m-%d %H:%M"))
     else "" end) as $lt
| select($lt == "" or $lt[0:10] == $d)
| (.message.content | txt | gsub("\\s+"; " ")) as $t
| select(($t | length) > 0)
| select($t | startswith("<local-command") | not)
| (if .type == "user" then 1500 else 500 end) as $lim
| "[\($lt[11:16])] \(.type | ascii_upcase): \($t[0:$lim])"
'

for f in "${files[@]}"; do
  name="$(basename "$f" .jsonl)"
  echo "## $name"
  jq -R -r --arg d "$day" "$filter" "$f" 2>/dev/null | head -n 400
  echo
done
