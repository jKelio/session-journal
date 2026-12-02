---
name: summary
description: Create the daily work log summary (SUMMARY.md) from the archived Claude Code sessions of a day
disable-model-invocation: true
argument-hint: "[YYYY-MM-DD] [push]"
---

Create the daily summary of my archived Claude Code sessions.

Arguments: `$ARGUMENTS`
- A date in `YYYY-MM-DD` form selects the day. Without one, use today (`date +%F`).
- The word `push` additionally pushes the worklog repository. Without it, only commit locally.

Steps:

1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/digest.sh" "${user_config.worklog_dir}" <date>` and read the output. It lists every archived session of that day as condensed user and assistant messages.
2. If the digest says there are no sessions, tell me that and stop.
3. Write `<worklog_dir>/<date>/SUMMARY.md` in ${user_config.summary_language}, with these sections:
   - **Overview**: two or three sentences on the day.
   - **By project**: one block per project (the project name is the first part of each session heading) with what was done, as short bullets.
   - **Decisions**: choices that were made and why, only if there were any.
   - **Open items**: things left unfinished or planned next, only if mentioned.
4. Rules for the summary: use only what the digest contains and invent nothing. Never copy secrets, tokens, passwords or personal data into it. Keep it to one screen.
5. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/commit-summary.sh" "${user_config.worklog_dir}" <date>` and append `push` as a third argument only if I passed `push`.
6. Reply with a two-line recap and the path of the summary file.

`<worklog_dir>` is `${user_config.worklog_dir}`. A leading `~` there means my home directory.
