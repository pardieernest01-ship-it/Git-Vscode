# 🧩 VS Code AI Tools & API-Key Safety — Your Six Tools, One Safe System

> **What you're building (so recommendations fit *you*):** the Creative Builder Home in this repo — 9 homes (`01`–`09`), 6 starter web apps, the Human Development Project, plus two local PowerShell helpers — built inside **VS Code Stable** with a stack of AI coding tools: **Claude Code, Codex, Muse, Cline, Kilo Code** (and “free Claude” lookalikes floating around). **Your hardest problem, in your words: security + API-key handling and safe-keeping.** This guide + the audit script below solve exactly that.

## 🛠️ Step 0 — Run the audit (2 minutes, local only)
1. First prove the tool: `tools\Audit-VsCode-ApiKeys-And-Projects.ps1 -SelfTest` → expect PASS.
2. Double-click `tools\RUN-AUDIT.bat` (or run the script; add `-Paths "C:\...\source;D:\...\projects"` if your code lives elsewhere).
3. Open the Desktop report `VSCode-KeyAudit-...`: start at **00**, act on **03-FINDINGS-AND-GOALS**, verify with **02-API-KEY-MAP** + **04-PROJECTS-MAP**.
Guarantees: key **values never printed** (last-4 fingerprint only) · `.env` contents never read · git remote tokens stripped · paths show `[HOME]` · nothing uploaded anywhere. Review before sharing anything.

## 🎛️ Your tools, one by one — where the key lives & the safest pattern
| Tool | How it logs in / stores keys | Safest pattern for you | Audit checks |
|---|---|---|---|
| **Muse / Copilot Chat** | GitHub account sign-in (subscription) — **no API key exists** | Keep sign-in. Nothing to leak. ⭐ | Extension presence |
| **Claude Code (official, Anthropic)** | Subscription login (OAuth in `~/.claude`) **or** `ANTHROPIC_API_KEY` | **Prefer subscription login.** If API key: User env var + Console monthly spend limit | `~/.claude` exists? CLI version? plaintext in settings? |
| **Codex (official, OpenAI)** | ChatGPT sign-in (tokens in `~/.codex/auth.json`) **or** `OPENAI_API_KEY` | **Prefer ChatGPT sign-in.** That auth file = password-grade. API key only via env var + budget | `~/.codex/auth.json` exists (never read) |
| **Cline** | Bring-your-own-key per provider, stored in extension storage/settings | One **scoped, capped** key for Cline only; rotate 3–6-monthly; free models when possible | Plaintext key-like values in settings (last-4) |
| **Kilo Code** | BYOK + free models, extension storage | Same as Cline; free-tier first, paid key capped | Same |
| **“Free Claude Code / free Copilot” lookalikes** | ⚠️ Unofficial wrappers/proxies — a classic **key-harvesting trap** | **Remove unless publisher is Anthropic/OpenAI/GitHub** or famous and audited. “Free” AI extensions that ask for *your* key are collecting keys | Flags `free+claude/copilot/gpt/codex` extension ids as HIGH |
| Continue / Roo / Windsurf (if present) | BYOK or sign-in | Local Ollama where possible; env-var keys | Classification + settings scan |

**The hierarchy (memorise):** ① subscription sign-in → ② User env var + spend limit → ③ extension Secret Storage (encrypted) → ④ per-project `.env` for *your app's* secrets only. **Never:** plaintext in `settings.json`, paste into chat/screenshots, commit to git, reuse one key across tools.

## 🔑 Setting a User env var (Windows, beginner-safe)
Settings → search “environment variables” → *Edit the system environment variables* → **Environment Variables…** → under **User variables**: New… → Name `OPENROUTER_API_KEY`, Value = your key → OK → **restart VS Code fully**. (PowerShell alternative: `setx OPENROUTER_API_KEY "the-key"` — same result; never type real keys into chat to ask me to do this — type them only on your own PC.) Then delete the key from any settings.json field and **rotate that key** (it lived in plaintext).

## 🚨 Reading your findings (priority = order of action)
- **CRITICAL — secret-type file tracked in git** (`.env`, `.pem`, `auth.json` committed): **rotate the key first** ( assume copied forever), then untrack + purge history, add `.gitignore`. Deleting today's file does *not* erase yesterday's commits.
- **HIGH — plaintext key in settings.json / MCP env block / `.env` not gitignored / Defender off / unofficial free extension:** move/remove/ignore/turn-on this week; rotate anything that sat in plaintext.
- **MEDIUM — BYOK tool present / no repos found:** set spend limits + rotation dates; re-run audit with correct `-Paths`.
- **INFO/OK — key only in env vars, repos clean:** you're doing it right; keep the monthly drill.
03-FINDINGS-AND-GOALS turns each finding into tick-box goals (plus standing goals: password manager, 2FA everywhere, monthly re-audit) — your decisions/goals engine, regenerated fresh each run.

## 🔁 Your monthly 10-minute key drill
1. Re-run audit (`-SelfTest`, then bat). 2. Glance at provider spend dashboards (Anthropic Console, OpenAI Platform, OpenRouter, NVIDIA) — surprise spend = rotate now. 3. Tick goals in ClearMind/planner. 4. Confirm every repo's `.gitignore` has `.env*` + key patterns (template: folder 08 basics in [`DEVELOPER-SECRETS-AND-API-KEYS.md`](./DEVELOPER-SECRETS-AND-API-KEYS.md)).

> Companion docs: [`DEVELOPER-SECRETS-AND-API-KEYS.md`](./DEVELOPER-SECRETS-AND-API-KEYS.md) (basics) · [`AUTOMATION-AND-AI-DELEGATION.md`](./AUTOMATION-AND-AI-DELEGATION.md) (what to delegate) · `tools/` scripts run only on your PC. **Your stack can be powerful *and* safe: sign-in first, env vars second, capped keys always, official publishers only.** 🛡️
