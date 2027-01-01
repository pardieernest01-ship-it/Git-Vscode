# 🖥️ Scan My Machine — Beginner Guide (PowerShell)

> Goal: help me understand **all** your Human Development Project files and other
> projects on *your* computer — so nothing is left behind — **without handing over your whole machine or any secrets.**
>
> The script only creates a *report folder on your machine*. You review it, remove anything private, then upload the report zip here. Nothing is sent anywhere by the script itself.

## What you need
- A Windows PC • PowerShell (already on Windows) • 10–20 minutes
- The script: `09-human-development-project/tools/Scan-HumanDevelopmentProjects.ps1`
  (easy launcher: `RUN-SCANNER.bat` in the same folder)

## Step 1 — Get the script onto your PC
Download/clone this repo from GitHub, **or** copy `Scan-HumanDevelopmentProjects.ps1` + `RUN-SCANNER.bat` into a folder you can find (e.g. Desktop → `HDP-Scanner`).

## Step 2 — Run it (easiest: double-click)
Double-click **`RUN-SCANNER.bat`**. It opens PowerShell, runs the scanner in **Safe mode**, and pauses with “press any key” at the end.

> **First-time confidence check (optional, 20 seconds):** in PowerShell in the script folder run `.\Scan-HumanDevelopmentProjects.ps1 -SelfTest` → expect `SELF-TEST PASSED`. It only tests fake examples; it scans nothing.
- When asked: **paste the folders where your work lives**, separated by `;`
- Good examples: `C:\Users\YOURNAME\Documents; C:\Users\YOURNAME\Desktop\HDP-Scanner; C:\Users\YOURNAME\Downloads`
- Even better: add your specific project folders (e.g. `...\Documents\Human Development`, video/content folders, code folders).
- ⚠️ Do **not** scan the whole `C:\` drive. Specific folders = faster + safer. Press Enter alone to use sensible defaults (Documents/Desktop/Downloads that exist).

## Step 3 — (Optional, later) Deeper mode
Safe mode already gives me: file names, sizes, dates, folder tree, project detection (code repos etc.), README headings, relevance ranking, and a missing-pieces checklist.
**Only if you are comfortable**, run deeper mode to also include short text previews (first ~1,200 characters, secrets auto-masked) from documents/scripts/code:
```powershell
powershell -ExecutionPolicy Bypass -File .\Scan-HumanDevelopmentProjects.ps1 -IncludeTextPreviews -IncludeOfficeText -Paths "C:\Users\YOURNAME\Documents\Human Development"
```
The `RUN-SCANNER.bat` runs Safe mode. Deeper mode is your choice — review every preview before uploading either way.

## Step 4 — Review before you share (leader’s check — 5 minutes)
Open the report folder (script prints its path; usually on Desktop: `HDP-Inventory-<date-time>`):
- [ ] Read `INVENTORY.md` — does it match your world?
- [ ] `REVIEW-BEFORE-UPLOAD.md` — follow it. Delete anything private (contacts, personal IDs, other people’s stories/details).
- [ ] Skim `previews\` if present (deeper mode): remove/redact anything you don’t want shared.
- [ ] Fill `FILL-ME-FIRST.md` lightly: where things live (folder *names* only), what the Institute is called now, pilot place/audience, WhatsApp group status. **No passwords, keys, phone numbers, or medical details — ever.**

## Step 5 — Zip & upload here
Right-click the report folder → **Send to → Compressed (zipped) folder** → upload the `.zip` in our next message with a line like:
> “Scanner report attached. Institute name now: ______. Pilot audience: ______. Deep mode: yes/no.”

## Step 6 — ChatGPT exports? Run the Indexer too
As each account export ZIP arrives (see `GATHER-CHATGPT-DATA-GUIDE.md`), put zips in one folder (renamed `E01_theme_date.zip`) and run:
`powershell -ExecutionPolicy Bypass -File .\Index-ChatGptExports.ps1 -Paths "C:\path\to\ChatGPT-Exports"`
Review `MASTER-INDEX.md` / `PROJECT-MAP.md` / `DUPLICATES.md`, zip that report, upload it. One master map across all accounts — originals stay private on your PC.
Optional first check: `.\Index-ChatGptExports.ps1 -SelfTest` -> expect `SELF-TEST PASSED`.

## What the script protects by default
- Skips secret-type files entirely (`.env`, keys, credential/password/token files, wallets) — *names of those are not even listed.*
- Skips heavy/system folders (`node_modules`, `.git` internals, virtualenvs, caches…) for speed/safety.
- Masks emails, Ghana-Card-like IDs, long number strings, and common API-key/password patterns **inside previews**.
- Refuses drive-root / Windows-folder scans unless you explicitly add `-ForceBroadScan`.

## What I’ll do with your report
1. Map every found asset to the blueprint pillars (proposals, training, content/scripts, WhatsApp, media, software, proof…).
2. List duplicates, outdated versions, and **missing pieces** (your `MISSING-PIECES-AND-QUESTIONS.md` becomes our build list).
3. Update the Human Development Project in this repo: organisation, next tools/apps, content systems, and a phased pilot plan — built from *your* real files, nothing left behind.

## Troubleshooting (plain answers)
- **“Execution policy” errors:** use `RUN-SCANNER.bat`, or run exactly: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force` then the command above in that same window.
- **Folder looks empty:** you may have missed the folder where files live (Downloads? a USB drive? Google Drive desktop folder?). Add it and re-run — reports are timestamped, no harm in several.
- **Very slow:** you scanned too broad. Cancel (`Ctrl+C`), re-run with specific project folders.
- **Phone-only files:** WhatsApp media/exports on your phone won’t be seen. Later, copy *selected* folders (not whole chats with private contacts) to PC, or just list them in `FILL-ME-FIRST.md` by name/purpose.
