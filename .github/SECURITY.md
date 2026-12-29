# 🛡️ Security Policy — Git-Vscode / Creative Builder Home

## Supported version
The `main` branch (and the open PR branch) — this is a learning project; fixes land on the working branch first, then merge.

## Reporting a vulnerability or a leaked secret
**Do not open a public issue containing secrets, personal data, or exploit details.**

1. If a key/password leaked: **revoke/rotate it first** in the provider dashboard, then report.
2. Use GitHub's private vulnerability reporting if enabled for this repo (**Security → Report a vulnerability**), or contact the repo owner privately through GitHub.
3. Include: what, where (file/path), impact, and how to reproduce — with secrets already redacted/rotated.

## Scope notes for this repo
- Apps are static (HTML/CSS/JS) with **no backend, no accounts, no external requests**; data stays in the browser's local storage on the user's device.
- PowerShell tools in `09-human-development-project/tools/` run **only on the user's own PC** and send nothing anywhere. Reports must be reviewed/redacted by the user before sharing.
- Never commit: `.env`/keys/credentials, filled account registries, ChatGPT export ZIPs/JSON, scanner reports, or other people's private information. `.gitignore` + CI secret-pattern checks enforce the basics.

Thank you for helping keep learners safe. 💛
