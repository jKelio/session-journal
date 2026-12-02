#!/usr/bin/env bash
# One-time setup of a worklog git repository with a secret-scan pre-commit hook.
# Usage: init-worklog.sh [worklog-dir]   (default: ~/claude-worklog)
set -eu

dir="${1:-${WORKLOG_DIR:-$HOME/claude-worklog}}"
dir="${dir/#\~/$HOME}"

mkdir -p "$dir"
[ -d "$dir/.git" ] || git -C "$dir" init -q -b main

hook="$dir/.git/hooks/pre-commit"
cat >"$hook" <<'EOF'
#!/usr/bin/env bash
# Secret scan for archived transcripts. Transcripts contain tool output and may
# contain tokens or .env content. Set SESSION_JOURNAL_REQUIRE_GITLEAKS=1 to
# refuse commits when gitleaks is not installed.
if command -v gitleaks >/dev/null 2>&1; then
  if gitleaks git --help >/dev/null 2>&1; then
    exec gitleaks git --pre-commit --staged --redact
  else
    exec gitleaks protect --staged --redact
  fi
fi
if [ "${SESSION_JOURNAL_REQUIRE_GITLEAKS:-0}" = "1" ]; then
  echo "gitleaks not installed and SESSION_JOURNAL_REQUIRE_GITLEAKS=1: refusing commit" >&2
  exit 1
fi
echo "session-journal: WARNING gitleaks not installed, transcripts are NOT scanned for secrets" >&2
exit 0
EOF
chmod +x "$hook"

echo "Worklog repository ready: $dir"
command -v gitleaks >/dev/null 2>&1 || echo "Note: gitleaks is not installed, install it before pushing anywhere."
echo "Add a remote with: git -C \"$dir\" remote add origin <url>"
