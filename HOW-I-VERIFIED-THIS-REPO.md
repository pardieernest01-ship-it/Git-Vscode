# 🔍 How I Verified This Repo — Evidence, Not Just Promises

> You asked: *“Convince me. Show me how verified it is before I trust it.”*
> Fair. A leader verifies. Here is exactly what was checked, what passed,
> and — just as honestly — what was **not** checked or fixed yet.

*Last verified: 29 Dec 2026. Repo total: 100 files · 66 markdown guides · 7 web pages (home hub + 6 apps). Scanner addendum below.*

## ✅ Checks that PASSED

| Check | How | Result |
| --- | --- | --- |
| JavaScript syntax (6 apps) | `node --check` on every `app.js` | ✅ 6/6 pass |
| Broken guide links | Scripted scan of every markdown link in all `.md` files | ✅ 0 broken |
| App element IDs | Every `getElementById/$("…")` matched against its HTML | ✅ 0 missing in 6/6 apps |
| Home-hub links | Every app card link resolved to a real folder | ✅ 6/6 exist |
| Web serving | Local HTTP server requested hub + all 6 apps | ✅ HTTP 200 for all |
| Redactor logic | Test string with fake email/phone/account/year run through masking code | ✅ Masks email/numbers, leaves ordinary years |
| Decision Lab maths | Min/max sanity (5 criteria × 1–5) | ✅ Range 5–25 as designed |
| Secret hygiene scan | Search for accidental keys/phones in new files | ✅ None found (examples use fake placeholders) |
| Git for Windows updater (Update-Git-Windows.ps1) | Official-release API checked live (latest Windows build = v2.56.1.windows.2, 2026-11-30); script static-checked |
| System Readiness Test (Test-SystemReadiness.ps1) | Static PS checks (ASCII/balance); live run pending your PowerShell 7 paste-test |
| VS Code AI-tools & API-key audit script | Python mirror tests (9/9: masking, URL token-stripping, settings flatten, classification) + static PS checks; live run pending your `-SelfTest` |
| Security audit fixes (LICENSE, gitignore, [HOME] path protection, snippets-off default, safe DOM, ClearMind wipe, CI + checker) | `python3 tools/check-repo.py` local run | ✅ ALL CHECKS PASSED (links/ids/secrets/size) + 6/6 JS syntax |
| ChatGPT Export Indexer + ClearMind Export Watch | Python mirror tests vs your real .data.json formats (4 uploads) + synthetic official conversations.json ZIP; ClearMind JS syntax + ID check | ⚠️ Logic ✅ · live PowerShell run pending your `-SelfTest` on Windows |
| HDP PowerShell scanner | Static review (balanced braces/parens, ASCII-only) + Python mirror tests of masking/secret/category logic | ⚠️ Logic ✅ · **Live PowerShell run pending your first `-SelfTest`** (this sandbox has no PowerShell; binary download blocked). Script ships with `-SelfTest` — run it first, expect PASS |

## 🔎 Privacy & news claims — primary sources checked (29 Dec 2026)
- **Google Gemini:** official Gemini Apps Privacy Hub states Google does not sell personal information; also discloses human review, up-to-3-year retention of reviewed chats, training controls, and connected-app risks. → Summarised claim-by-claim in `08-ai-safety-and-privacy/GOOGLE-GEMINI-NEWS-CHECK.md`.
- **ChatGPT:** OpenAI Data Controls FAQ — *Improve the model for everyone* opt-out, Temporary Chats, export. → `PROVIDER-SAFETY-CHECKLIST.md`.
- **Claude:** Anthropic Privacy Center — model-improvement opt-out, Incognito chats, 30-day deletion, feedback retention. → checklist doc.
- **OpenRouter:** official provider-logging/ZDR docs — per-provider policies, ZDR routing, logging opt-ins. → checklist doc.
- **OpenCode:** official terms/privacy — your content follows the connected model provider’s retention policy. → checklist doc.
- General AI-privacy habits cross-checked with regulator/expert guidance (e.g. Office of the Privacy Commissioner of Canada: limit/alter personal details, adjust settings, never share minors’ info).

## ⚠️ Honest limits — what “verified” does NOT mean here
1. **Not 100% “best” or guaranteed.** No honest builder can promise that. This is verified *beginner-solid*, not a professional security audit.
2. **No click-through browser automation:** apps were syntax-, ID-, link- and server-checked; your tapping in the preview is the final real-device test (different phones/browsers may differ).
3. **Static apps only:** data saves in *your browser* (`localStorage`). No accounts/database yet — by design for safety/simplicity. Clearing browser data clears app data.
4. **Ghana Help Finder entries are resource *types*, not verified real addresses/phones.** A real launch needs in-person verification + permission (its README explains).
5. **Provider menus change.** Settings paths were correct against official pages on 29 Dec 2026; re-check labels in-app if yours differ. Policies ≠ practices in every edge case — redact-first remains the rule.
6. **Human Development Project is a blueprint, not results.** No pilot with disabled people/families has happened yet; Phase 1 listening comes before any claims.
7. **AI (including me) can be wrong confidently.** Verify important facts/decisions with primary sources and trusted humans — the repo teaches you how.

## 🛡️ How *you* can verify in 10 minutes (no trust required)
1. Open each app from the home page; tap every button once. Note anything odd.
2. Run the Code Words Quiz to the end; open *Review all answers*.
3. In Privacy Checkup, mask a **fake** draft (example in placeholder) and read the output.
4. In ClearMind, score a small real decision; confirm the “lean” maths matches your 1–5 inputs.
5. On GitHub, open the **PR** (see `GITHUB-PR-PLAIN-ENGLISH.md`): read the changed-file list — that page is your inspection window. Merge only what you understand.

## 🤝 My trust promise, restated honestly
I will show my checks, name my limits, cite primary sources for safety claims,
keep your data out of commits, and invite your inspection — every time.
**Trust is earned by checking. You checking is the system working.**
