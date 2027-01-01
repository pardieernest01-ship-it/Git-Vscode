# 🔑 Developer Secrets & API Keys — Your Digital House Keys

> Beginner developer rule: **AI companies, GitHub, and strangers must never receive your house keys.**
> An *API key* is a secret password-code that lets your app use a service (e.g. OpenRouter, Google, NVIDIA) — and bills *you*.

## Words in plain English
- **Secret / credential:** any password, API key, token, PIN, or private link.
- **Environment variable (`.env` file):** a private file on *your* computer where secrets live, so code can read them without writing them in public.
- **`.gitignore`:** a list telling Git “never upload these files” — this repo already ignores `.env`, keys & credentials. Check before every commit!

## Never do these
- ❌ Paste an API key/password into ChatGPT/Claude/Gemini/OpenCode prompts (“fix my code: `sk-…`”) — the key is now in a chat log.
- ❌ Write keys directly in `app.js`/HTML and push to GitHub (bots scan public repos within minutes!).
- ❌ Screenshot dashboards showing keys; commit `.env` files; share keys in WhatsApp groups.
- ❌ Reuse one password everywhere (one leak unlocks your whole digital life).

## Safe beginner pattern (when you reach APIs)
```
my-project/
  .env            ← secrets live here (NEVER committed; in .gitignore)
  .env.example    ← shows NAMES only:  OPENROUTER_API_KEY=your_key_here
  app.js          ← reads the key at runtime; contains no real secret
```
1. Create the key in the provider dashboard; copy it **once** into `.env`.
2. Commit `.env.example` (names + fake placeholders) so collaborators know what to create.
3. If a key ever leaks (chat, GitHub, screenshot): **revoke + replace it immediately** in the dashboard. Old key dies; new key lives.

## Using coding AI (OpenCode/ChatGPT…) safely
- [ ] Work in a **copy or branch**; review every change (the diff) before accepting.
- [ ] Remove/comment secrets from files *before* asking AI to read them; share the smallest snippet needed.
- [ ] Check which model provider OpenCode is routing to, and that provider’s retention policy.
- [ ] Never let AI run terminal commands you don’t understand; ask it to explain the command first, in plain words.
- [ ] After AI edits: run/test the app yourself. AI code can look confident and still be wrong — or unsafe.

## GitHub account safety (your repo home)
- [ ] Strong unique password + **two-step verification** on GitHub (and on the email that resets GitHub).
- [ ] Keep this repo rules: no private phone numbers/IDs/students’ details in files, issues, or commits.
- [ ] Before pushing: glance at changed files (`git status` / GitHub diff). Surprises? Stop and check.

## The leader’s habit
Leaders protect people’s data like they protect people: **minimum necessary, with permission, for a clear purpose** — or not at all. When in doubt: redact, ask, or leave it out.
