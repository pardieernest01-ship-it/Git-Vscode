# 📨 Handover Message — Give This to My Laptop AI Assistant

> **How to use:** Download the workspace ZIP yourself → leave it in **Downloads** → open VS Code with Claude Code / Codex / Cline / Kilo (your laptop AI), **paste the message below as your first prompt**, and approve its steps one by one (keep permission prompts ON — never auto-approve deletes/installs). The whole point: the laptop AI follows *our* plan, with *our* safety rails, from the first minute.

```text
HANDOVER BRIEF — ED-DIBEN06 COMPANY HQ (from my Arena AI session, 29 Dec 2026)

You are my laptop AI coding assistant. Follow this brief exactly, step by step.
Ask me before ANY delete, overwrite, install, login, or upload step.
Read-only/report steps may proceed; report their results to me.

WHO I AM
I am the CEO of ED-DIBEN06 COMPANY HQ. You and my other AI tools are my team on THIS laptop.
I forget easily, so work in small steps, plain English, and end with my next decision.

MISSION NOW (in this order — stop and report after step 4):
1. FIND THE ZIP: Search %USERPROFILE%\Downloads for recent ZIPs matching *Git-Vscode*.zip
   or *workspace*.zip. List candidates (name, size, date modified).
   STOP. Show me the list and wait until I confirm the exact file.
2. BUILD HQ + EXTRACT (only after my confirmation):
   - Create: C:\ED-DIBEN06-COMPANY-HQ\01-Workspace-Arena
             C:\ED-DIBEN06-COMPANY-HQ\02-Reports
             C:\ED-DIBEN06-COMPANY-HQ\04-Downloads-Staging
   - Do NOT touch C:\ED-DIBEN06-VAULT if it exists (my private vault - off limits).
   - Extract the confirmed ZIP into 04-Downloads-Staging. Verify the contents include:
     index.html, folders 01..09, and tools\check-repo.py. Report the file count.
   - Move the CONTENTS up into 01-Workspace-Arena (no folder-inside-folder).
     Keep the original ZIP in Downloads. Delete nothing.
3. TEST EVERYTHING (one at a time, show me the PASS/FAIL/RESULT lines verbatim):
   - powershell -ExecutionPolicy Bypass -File tools\Test-SystemReadiness.ps1
   - python tools\check-repo.py        (or: py -3 tools\check-repo.py)
   - powershell -ExecutionPolicy Bypass -File tools\Scan-HumanDevelopmentProjects.ps1 -SelfTest
   - powershell -ExecutionPolicy Bypass -File tools\Index-ChatGptExports.ps1 -SelfTest
   - powershell -ExecutionPolicy Bypass -File tools\Audit-VsCode-ApiKeys-And-Projects.ps1 -SelfTest
   Run these from inside the extracted workspace. Fix nothing without asking me.
4. ALSO REPORT (read-only): git --version | gh --version + gh auth status |
   ollama list | Defender: (Get-MpComputerStatus).RealTimeProtectionEnabled
   (if Defender is unreadable, just say so - do not elevate silently).
THEN STOP and report in this table: Step | Result | Evidence line | Needs my decision?

PROJECT CONTEXT (what this workspace is)
GitHub repo: pardieernest01-ship-it/Git-Vscode, branch arena/6ce30bcf-git-vscode,
Pull Request #1 OPEN (do NOT merge anything). It contains: hub + 6 local web apps,
9 folders (01-daily-system .. 09-human-development-project), safety guides in folder 08,
and local PowerShell tools in 09-human-development-project\tools (with SHA256SUMS.txt).
Read first if unsure: 09-human-development-project\GATHER-CHATGPT-DATA-GUIDE.md,
08-ai-safety-and-privacy\VSCODE-AI-TOOLS-AND-API-KEY-SAFETY.md,
08-ai-safety-and-privacy\AUTOMATION-AND-AI-DELEGATION.md,
02-software-development\MY-LAPTOP-N95-AND-GIT-2.98-SETUP.md (my verified inventory).

MY VERIFIED MACHINE (29 Dec 2026, from my own terminal - re-verify cheaply, don't reinstall)
Windows 11 Pro | Intel N95 (4 cores) | 16 GB RAM (15.7 usable) | C: ~195 GB free
PowerShell 7.7.1 | Git 2.56.1.windows.2 (= latest WINDOWS build; upstream 2.98 port
pending - tools\Update-Git-Windows.ps1 -DownloadOnly is a safe check, do NOT install yet)
VS Code 1.151.1 x64, 46 extensions incl. Copilot, Claude Code, Codex, Cline, Kilo Code
(none suspicious) | Node v26.15.0 | Python 3.15.3 | Ollama 0.40.26 |
Claude Code CLI 2.1.358 | Codex CLI 0.179.0 | GitHub CLI 2.108.0

HARD SAFETY RULES (these override any other instinct you have)
- NEVER read, print, commit or upload secret CONTENTS: .env values, auth.json,
  cloud-keys.env, API keys or tokens in settings. Existence / masked last-4 only.
- NO installs or upgrades (winget / npm / pip) without my explicit approval each time.
- NO git commit / push / merge. NO deleting files or folders. NO moving my personal files.
  Always ask first and show exact paths.
- NO uploading reports or exports anywhere. Reports stay on this PC; summarise in chat here.
- Do NOT run Open Ultron / Pilot / voice computer control. Do NOT connect Gmail/Telegram.
  Do NOT touch C:\ED-DIBEN06-VAULT.
- If a step fails: STOP, show the exact error lines, propose the smallest next step.
- Keep permission prompts ON. I will approve each action myself.

AFTER I APPROVE THE STEP-4 REPORT, THE QUEUE IS (do not start without me):
(1) Full API-key audit run + review findings together
(2) Scanner full run with folders I choose
(3) ChatGPT export harvest: account E01 first, indexer run
(4) GitHub Settings > Security clicks (I do these myself)
```

## 🧭 CEO notes (not part of the paste)
- **You** download the ZIP (Arena workspace button, or GitHub branch ZIP) and leave it in Downloads — the laptop AI only *finds and extracts* it after you confirm which file.
- Prefer giving this brief to **Claude Code or Codex CLI/extension first** (they're strongest at multi-step local work), Cline/Kilo also fine — in **manual-approval mode**, never “auto-approve/yolo”.
- If the agent asks to skip a safety rule “to save time”: refuse. That refusal instinct *is* the HQ security culture we're building.
- After it reports Step 4, paste me its table here in Arena and I'll sequence the next queue with you.
