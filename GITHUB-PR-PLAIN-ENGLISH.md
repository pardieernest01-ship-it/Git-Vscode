# 🚪 What Is a PR? — Pull Requests in Plain English

> You asked: “I don’t know what PR is.” Perfect question. Here is the whole idea
> with **zero jargon**, then the few real words translated.

## The one-picture explanation

Imagine your repo is a **book you are writing chapter by chapter**.

- **`main`** = the published book everyone reads (the “official” version).
- **A branch** = a photocopy of the book where you can scribble new pages safely. Published book untouched while you experiment. *(Our current work lives on branch `arena/6ce30bcf-git-vscode` — think of it as my writing desk copy.)*
- **Commit** = saving those scribbles with a short note: “what I changed & why.”
- **PR (Pull Request)** = you hand the editor your photocopied pages and say:
  *“Please pull these changes into the published book — but check them first.”*
- **Review / Diff** = the editor compares page by page: what’s new, what changed, what was removed. *(“Diff” just means differences.)*
- **Merge** = the editor agrees and adds your pages into the published book.
- **Push** = sending your saved changes up to GitHub’s library shelves.

So a PR is **not a program and not a payment**. It is a polite, checkable *request*: “Please merge my branch into main.”

## Why use PRs at all? (especially for a leader-builder)
1. 🛡️ **Safety:** nothing reaches the official version unchecked.
2. 👁️ **Visibility:** anyone can see exactly what changed, line by line.
3. ↩️ **Undo-able:** if something is wrong, you can fix or close it without harming `main`.
4. 🤝 **Teamwork:** teachers/students/friends can suggest pages without overwriting yours.

## What happens when *I* (your AI builder) ask for a PR
Because I work on a separate branch (not directly on `main`), the natural final step is:
1. I finish changes on the branch → commit → push.
2. GitHub shows a button: **“Create pull request.”**
3. The PR page lists every changed file (the diff).
4. **You** (or a reviewer you trust) read the summary, open files, even run the apps.
5. Happy? Press **Merge** → changes enter `main`. Not happy? Comment what to fix; I revise on the branch.

You are never forced. A PR left unmerged harms nothing — it is simply a draft proposal.

## Your 5-minute PR checklist (before merging anything — mine included!)
- [ ] Read the PR title & summary: “what changed and why” in plain words?
- [ ] Skim the diff: any surprises, private data, or secrets? (Search for phone numbers, keys!) 
- [ ] Open/run the apps if code changed (double-click `index.html`).
- [ ] Ask: “Would I be comfortable if this became the official version?”
- [ ] Merge only when *you* understand and approve. Ask questions first — that is leadership, not delay.

## Words you’ll meet on GitHub, translated
| Word | Plain meaning |
|---|---|
| Repository / repo | Project folder (this whole book) |
| Branch | Safe copy / side road for experiments |
| Commit | Saved snapshot + note |
| Push / Pull | Send up to GitHub / bring down to your computer |
| PR / Pull Request | “Please merge my copy into the official book” |
| Diff | Side-by-side list of changes |
| Merge | Add the changes in (officially) |
| Review | Reading & checking before merging |
| Fork | Your own photocopy of someone else’s book |
| Issue | A note saying “problem / idea to discuss” |

## Practice safely
In this repo you can look at the branch → **Pull requests** tab on GitHub any time.
If none exists yet, that’s fine: our work is already pushed on the branch; creating the PR is the single button step above. When you’re ready, say **“show me how to merge”** and I’ll walk you through it live, screen by screen — no rush, no pressure.

> Remember our verification rule: **trust is earned by checking.** A PR exists precisely so you *can* check. That is a feature built for leaders like you — not homework.
