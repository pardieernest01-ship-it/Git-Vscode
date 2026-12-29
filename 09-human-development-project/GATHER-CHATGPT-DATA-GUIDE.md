# 📥 Gather My ChatGPT Data — Simple, Safe Harvest System (10+ accounts)

> For Eddie-Addie: many emails/accounts, many projects, one big preparation journey.
> **Golden rule first: never give any AI (including me) your passwords, login codes, or API keys.**
> You export; you review; you upload *files/reports* — never account access.

## The honest limitations (so you can plan calmly)
- Personal ChatGPT accounts **cannot be fully merged**. Officially you can export from one account and upload the exported JSON into a new conversation in a keeper account as reference — it does **not** recreate separate chats, projects/sidebar, subscriptions, settings, memories or files.
- Account switching (where available) keeps chats/billing/memory **separate** per account — convenient, but not a merge.
- ✅ **Our bridge:** export each account once → rename → run `tools/Index-ChatGptExports.ps1` (+ scanner) → one master index of *all* your conversations here. Knowledge unified; accounts safely untouched.
- Going forward: pick **one keeper (master) account** for new HDP work. Old accounts become archives (exported + indexed ⭐ “system of record” = your PC files + this repo).

## The 24-hour trap — and the forget-proof routine
Official timing: an export can take **up to 7 days** to arrive (email or SMS); the download link **expires 24 hours after you receive it**; download while signed into the *same* account; check inbox/**spam/promotions** (and SMS if phone-signup). If it expires or 7 days pass, request again / Privacy Portal.
**Routine that beats forgetting:**
1. **Request day (Mon-like):** in that account → Settings → Data controls → Export → Confirm. Immediately tick it in **ClearMind Companion → 📥 Export Watch** (code + date + status “Requested”).
2. **Daily 30-second check:** phone/email — search `OpenAI export` / `noreply@tm.openai.com`. ClearMind shows “Requested — watch daily”.
3. **Arrival day:** download *same day* (24h clock!), on a computer if the phone link sulks, signed into that same account.
4. **Rename the zip at once:** `E07_HDP-archive_2026-12-29.zip` (code_label_date). Move to your scanner folder. Tick “Downloaded” + run indexer later.
5. **Missed it?** No shame, no loss beyond waiting: request a fresh export. Deleted chats cannot be restored by an export.

## Account & project registry — codes, NOT emails (privacy!)
With 10+ emails, use **codes**. Keep the *filled* registry **private** (password-manager secure note or offline notebook) — never commit real email addresses + account maps to a public repo (that is a map for attackers). In this repo use only codes:

| Code | Theme/purpose (yours to fill privately) | Sign-in method (Google/Apple/email — no address here) | 2FA on? | Keeper/Archive | Export status |
|---|---|---|---|---|---|
| E01 | e.g. Human Development Institute | | ☐ | Keeper ⭐ | |
| E02 | e.g. Youth mental health / novel | | ☐ | Archive | |
| E03 | e.g. Fellowships / writing career | | ☐ | Archive | |
| E04–E10+ | …one row per account/project | | ☐ | | |

Recovery safety for many accounts: one password manager + 2-step on every email (email resets everything) — see `08-ai-safety-and-privacy/` checklists. Different email per project is *good compartmentalisation* — the registry + ClearMind watcher make it manageable, not messy.

## Gentle 3-week harvest plan (1 account at a time — no overwhelm)
- **Week 1 — Master + big three:** keeper account (HDP Institute), Youth-mental-health/novel account, Fellowships account. Export, download, rename, index.
- **Week 2 — Next 3–4 accounts:** export/index; note duplicates (indexer flags same conversation IDs/titles).
- **Week 3 — Remaining accounts + tidy:** export/index; mark each “archived-system-of-record = PC folder”; choose future keeper; connect scanner report.
- **One small rule:** request export for the *next* account only when the previous zip is safely renamed. Pipeline, not pile-up.

## After each zip lands (10 minutes)
1. Unzip *copies* only when indexing (keep original zip untouched as archive).
2. Run `tools/Index-ChatGptExports.ps1 -Paths "<folder with zips>"` → review `MASTER-INDEX.md`, `DUPLICATES.md`, `PROJECT-MAP.md`.
3. Upload the *index report* (and/or selected `.md` exports like the ones you shared) — not passwords/account details. Review snippets first!
4. I then weave new themes into the blueprint/novel/fellowship plans — nothing left behind.

## What about Notes / saved files / Projects inside ChatGPT?
Exports include chat history & relevant account data/files in the ZIP (check inside: `conversations.json` or numbered JSON files for large exports, plus any files/assets). Projects themselves don’t “move” — our indexer + this repo become your cross-account project memory. Save important project instructions/files *as documents on your PC* too (belt + braces).

## If an account is lost/inaccessible
Don’t panic-buy “recovery” services or share codes. Use official password reset on its email; if still locked out, Privacy Portal data request / OpenAI Support. Note it in the registry as “access pending” and move to the next account — harvest continues.
