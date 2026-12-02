---
name: setup
description: One-time setup of the worklog git repository with a secret-scan pre-commit hook
disable-model-invocation: true
---

Set up the worklog repository for the session-journal plugin.

1. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/init-worklog.sh" "${user_config.worklog_dir}"` and show me its output. A leading `~` in the directory means my home directory.
2. If the output says gitleaks is not installed, tell me to install it before I add a remote or push anything.
3. Tell me how to add a private remote if I want one: `git -C <worklog_dir> remote add origin <url>`. Do not add a remote or push anything yourself.
