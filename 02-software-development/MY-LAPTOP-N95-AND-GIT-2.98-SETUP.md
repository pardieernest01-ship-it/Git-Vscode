# 💻 My Laptop (Intel N95) + Git 2.98 Setup Plan

> Written for **this** machine — Intel N95 · 16 GB RAM · integrated Intel UHD graphics ·
> ~477 GB storage (~197 GB free). Keep it in the repo as your checklist memory.

## ✅ Verdict in one breath
Git 2.98 is **real, safe, and worth updating to — but it will not make your small projects faster.** Its speed wins target giant company repositories (hundreds of thousands of files). For our repo (90 small files), Git already runs in milliseconds on your N95. Update for **security + the beginner-friendly fixes**, not speed. Nothing breaks: Git 3.0's changed defaults (SHA-256, reftable) only apply to *brand-new* repos created after 3.0 — your existing repos keep working as-is.

## 🆕 What actually changed in 2.98 (and matters to you)
| Change | Plain English | For you |
|---|---|---|
| `transfer.connectivityCheck=incremental/auto` | After fetch/push, Git checks it received everything — new way only examines changed parts (GitHub enterprise repos: 68–98% less CPU) | Harmless default stays `full`; **leave it alone** — server-side trick mainly |
| `git status` hint | After a merge conflict, Git now says run `git merge --continue` instead of `git commit` | ⭐ Beginner-friendly — fewer wrong turns |
| Beginner tutorial rewritten | New ~1-hour `git help` tutorial + a conflicts guide (`gitmergeconflicts`) with links from merge/pull docs | ⭐ Learn from the official new path |
| `git blame` auto-ignore | Reads `.git-blame-ignore-revs` automatically (skips formatting-only commits) | Nice later; ignore for now |
| Faster `git log --follow` | A path-tracking slowdown (28s → ~7min on the Linux repo!) is fixed; plain `--follow` is fast again | Small daily win |
| Reflog expiry restored | Safety-period defaults fixed (90 days, not accidentally 30) | Quiet protection — good |
| Crash-safety (reftable footer) + alternates fixes | Fewer corruption risks; faster object reads in shared-object setups | Background safety |
| `git history squash` (experimental) | Fold a commit range into one without interactive rebase | ⚠️ Experimental — practice on throwaway branches only, with backup |

**Coming next (heads-up, no action):** 2.99 → then **3.0 + 2.99.1 together** (3.0 switches defaults for new repos: SHA-256 hashing, reftable ref storage, `main` branch name; Rust required only if *building Git itself*). Old names/settings keep working as aliases, so your scripts survive.

## 🛠️ Update checklist (10 minutes, official source only)
1. In PowerShell or VS Code terminal: `git --version` — write down your current number.
2. Download **only** from the official site `git-scm.com` (Download for Windows). Never from news-app links or random mirrors.
3. Run the installer; defaults are fine (choose “Git from the command line”, VS Code as default editor if asked).
4. Restart VS Code and GitHub Desktop.
5. Run `git --version` again → expect `git version 2.98.0...`.
6. Throwaway test: `git init` a tiny folder → `git add .` → `git commit -m "test"` → `git status`. Delete the test folder after.
7. Do **not** enable experimental/new-format settings (SHA-256, reftable, `history` squash) on real work yet.

> Remember: **Git ≠ GitHub.** Git is the independent open-source tool (started by Linus Torvalds, maintained by Junio Hamano) that runs *on your laptop*; GitHub is the website that hosts repos. Updating Git updates your local engine — VS Code uses that same installed Git.

## 🖥️ VS Code + GitHub Desktop on an N95 — how to stay snappy
Your N95 is an efficient 4-core chip (great battery manners, modest turbo muscle) and 16 GB RAM is genuinely comfortable — **if** you keep the heavyweights in turns, not all at once.

- **One primary Git home:** VS Code's Source Control panel uses your installed Git (now 2.98). GitHub Desktop carries its **own bundled Git** and updates itself separately (Menu → Help → About / check updates) — updating system Git does *not* change Desktop's copy, and vice-versa. Pick VS Code daily; open Desktop only for visual history/blame. Both open at once = wasted RAM, not conflict.
- VS Code settings that help (Settings JSON): `"git.autofetch": false`, exclude big folders: `"files.watcherExclude": { "**/node_modules/**": true }`, `"search.exclude": { "**/node_modules/**": true, "**/dist/**": true }`.
- **Extensions discipline:** keep few. Heavy ones (big AI chat agents, mega linters) tax an N95 — install, try, remove if the fan tells stories. Simple HTML/CSS/JS + PowerShell editing is effortless on this chip.
- Close the browser (or its many tabs) while VS Code + Desktop + a local AI are all open. Plug in power for indexing/AI jobs; battery-saver slows the CPU on purpose.
- **Local AI honesty:** with integrated graphics (no gaming GPU), local models run on CPU only. Tiny quantized models (1.5–3B) are usable-but-slow; 7–8B will crawl. Fine for a *trial* on redacted text — keep cloud-with-redaction as the practical tool, per `../08-ai-safety-and-privacy/AUTOMATION-AND-AI-DELEGATION.md`.
- **Storage:** ~197 GB free is plenty. Still: keep the private vault backed up (external drive/cloud encrypted), and clear old phone backups/videos before they silently eat the SSD.

## ✨ Declaude (the DevByte tool named “Declaude”)
Declaude by Stylometrics rewrites “assistant-voice” text into **plain English without changing meaning or code** — a Claude Code plugin, a hosted MCP server for Markdown files, or paste-in-the-browser; free tier exists, paid ~$5/month. Funny timing: *that is literally your learning style.*
- ⚠️ It is a **third-party cloud**: pasting text sends it out. Use only for **public drafts** (posts, README wording) — never vault material, exports, or private reflections.
- It does **not** run on your N95 (models are hosted), so no CPU cost — and no local privacy either. Our repo rule stands: redact first, paste second, publish third.

## 🔎 Sources checked (29 Dec 2026)
GitHub Blog “Highlights from Git 2.98” (21 Dec 2026) · GitLab “What's new in Git 2.98.0?” · LWN release note (161 contributors) · git-scm.com (latest = 2.98.0, 2026-12-21). DevByte's headline was accurate; details verified above before trusting them — always land on the official post.

## ✅ Verified on MY laptop - 29 Dec 2026 (from my own PowerShell 7.7.1 terminal)
| Item | Version found | Status |
|---|---|---|
| PowerShell | 7.7.1 (Core) | PASS - matches plan |
| Windows | 11 Pro (build 26300) | PASS |
| Git | 2.56.1.windows.2 | PASS-WAITING - this IS the latest Git for Windows build available (verified via official GitHub API 29 Dec 2026); the upstream 2.98.0 Windows port has not landed yet. Run `tools/Update-Git-Windows.ps1` any time - it fetches + hash-verifies the newest Windows build the day it appears |
| VS Code | 1.151.1 (x64) + 46 extensions | PASS - AI team detected: Copilot, Claude Code (official), Codex (official), Cline, Kilo Code; no suspicious 'free AI' extension flagged |
| Node.js | v26.15.0 | PASS |
| Python | 3.15.3 | PASS - repo checker can run |
| Ollama | 0.40.26 | PASS - local-AI trials possible (CPU-slow on N95; check `ollama list` for models) |
| Claude Code CLI | 2.1.358 | PASS |
| Codex CLI | 0.179.0 | PASS |
| GitHub CLI (gh) | 2.108.0 installed via winget (installer hash verified, after network retries) | PASS once a NEW terminal confirms `gh --version`; then browser sign-in `gh auth login` (never paste tokens in chat) |
| Disk C: | ~195.6 GB free | PASS |
| Audio devices | 3 detected | Ready for mic/voice trials when supervised |
HQ folder caution (spotted 29 Dec 2026): the HQ folder sits under OneDrive Desktop, which **syncs to Microsoft cloud**. Fine for code/workspace (extra backup), but keep `03-Vault-PRIVATE` (exports, registries, journals) OUTSIDE OneDrive-synced folders, e.g. `C:\ED-DIBEN06-VAULT`. Script-friendly tip: plain-ASCII folder names (no spaces/dashes-of-long-type) break fewer tools - `ED-DIBEN06-COMPANY-HQ` works better than names with spaces. Also seen working: Python venv activation (Ignite Studio Navigator) and `npm install @huggingface/inference` (HF cloud client - keep any HF token in an env var only, never in code/chat).
Still to confirm: Defender real-time status (Windows Security), extracted-workspace readiness run (tools/RUN-READINESS.bat), and the three PowerShell SelfTests (scanner, indexer, key-audit).
