# session-journal

A Claude Code plugin that keeps a work log of your sessions.

- **Automatic archive:** when a session ends, a `SessionEnd` hook copies its transcript to `<worklog>/<YYYY-MM-DD>/<project>-<session-id>.jsonl` and commits it locally.
- **Daily summary:** `/session-journal:summary` condenses the day's sessions into a `SUMMARY.md` (overview, per project, decisions, open items) and commits it.
- **Local by default:** the hook never touches the network. Pushing happens only when you ask for it.

## Install

```bash
claude plugin marketplace add jKelio/session-journal
claude plugin install session-journal@jkelio-tools
```

On first enable Claude Code asks for two options (change them later in `/config`):

| Option | Default | Meaning |
| :- | :- | :- |
| `worklog_dir` | `~/claude-worklog` | Where transcripts and summaries are stored |
| `summary_language` | `English` | Language of the daily summaries |

Requires `jq` and `git`. Recommended: [`gitleaks`](https://github.com/gitleaks/gitleaks).

## Set up the worklog repository (once)

```
/session-journal:setup
git -C ~/claude-worklog remote add origin <your-private-repo-url>   # optional
```

The setup skill creates the git repository and installs a pre-commit hook that runs gitleaks on every commit. Without gitleaks it only warns; set `SESSION_JOURNAL_REQUIRE_GITLEAKS=1` to refuse commits instead. You can also run `scripts/init-worklog.sh <dir>` directly.

## Daily use

```
/session-journal:summary                 # summary for today, commit locally
/session-journal:summary 2026-12-01      # a specific day
/session-journal:summary push            # also push to origin (if configured)
```

## Privacy

Transcripts are plain text and contain your prompts, code and tool output, which can include secrets or customer data.

- Keep the worklog repository **private** and think twice before pushing it anywhere your employer has not approved.
- Use a separate worklog directory (or a separate OS user / Claude config) per context, for example work and personal.
- The plugin installs no network code. The only network access is the `git push` you request explicitly.

## Notes and limits

- **Retention:** Claude Code deletes transcripts after 30 days by default. Archiving copies them before that. Do **not** set `cleanupPeriodDays` to `0`: that stops transcripts from being written at all, so there is nothing to archive.
- **Hook timeout:** `SessionEnd` hooks have a very short default budget, so the hook declares a 30 second timeout. It only copies a file and makes a local commit.
- **Resumed sessions:** a resumed session is archived again under the day it ends. The digest filters messages by their own date, so older days are not repeated.
- **Midnight:** a session that ends after midnight is filed under the end date. Its earlier messages will not appear in the previous day's summary.
- **Digest scope:** only user and assistant text is summarized. Tool calls, tool results and subagent traffic are left out.

## Layout

```
.claude-plugin/marketplace.json
plugins/session-journal/
├─ .claude-plugin/plugin.json
├─ hooks/hooks.json
├─ skills/{summary,setup}/SKILL.md
└─ scripts/{archive-session,digest,commit-summary,init-worklog}.sh
```

## License

No license file yet. Add one before accepting contributions or expecting reuse.
