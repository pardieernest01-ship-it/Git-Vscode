# 🧭 GitHub Tips & Tricks — Read the URL, Move Like an Engineer

> You asked: *“tips to navigate GitHub easily, the URL locator — where things go in the URL — so I can work like a software engineer.”*
> This is your pocket map. Dip in anytime; you don’t need to memorise it.

## 1) 🗺️ The URL locator — read any GitHub URL left → right
Every GitHub address is a sentence. Learn its parts once, and you’ll never feel lost:

```
https://github.com / OWNER / REPO / PAGE / BRANCH / folder / file.md #L12
 └─ website ──┘   └ person ┘ └ project ┘ └ what ┘└ which version ┘└── where ──┘└ line
```

| Part | Meaning | Example |
|---|---|---|
| `OWNER` | The person/org who owns it | `pardieernest01-ship-it` |
| `REPO` | The project box | `Git-Vscode` |
| `PAGE` | What kind of page | `blob` = view a file · `tree` = view a folder · `pull` = a Pull Request · `issues` · `actions` = CI checks · `releases` |
| `BRANCH` | Which version/copy | `main`, or my working branch `arena/6ce30bcf-git-vscode` |
| `folder/file` | The exact file | `02-software-development/README.md` |
| `#L12` | A line anchor (after the `#`) | `#L12` = line 12 · `#L12-L20` = lines 12–20 |

**Your repo in pieces:** `github.com/pardieernest01-ship-it/Git-Vscode/blob/arena/6ce30bcf-git-vscode/02-software-development/README.md`
→ Person → Project → (view file) → (branch) → (folder/file). *That’s all a URL ever is.*

### URL tricks worth knowing
| Trick | How | Why |
|---|---|---|
| Link to exact lines | Click a line number in a file (add Shift for a range) → URL gains `#L12-L20` → copy it | “Look at **this** line” — engineers whisper this way |
| Permanent file link | Press `y` on a file page | URL locks to that exact commit forever (never rots when `main` moves) |
| See one change | `/OWNER/REPO/commit/HASH` | Every commit gets its own page: message + diff |
| Compare two versions | `/compare/main...my-branch` | What’s different before you merge |
| PR diff only | Open the PR, add `/files` (or click *Files changed*) | Review just the changes |
| PR checks only | PR page → *Checks* tab | Did CI pass? (ours auto-runs every push ✅) |
| Raw plain text | Replace `blob` with `raw`, or use `raw.githubusercontent.com/OWNER/REPO/BRANCH/path` | Copy-paste code without page clutter |
| Download whole repo | Green **Code** button → *Download ZIP* | A snapshot file, no Git needed |
| New-issue shortcut | `/issues/new?template=bug_report.md` | Opens a pre-filled form (templates live in `.github/ISSUE_TEMPLATE/`) |
| Plain diff | Add `?plain=1` to a diff URL | Turns off fancy rendering; faster, clearer |

## 2) ⌨️ Keyboard shortcuts (works when you’re *not* typing in a box)
Press **`?`** anywhere on GitHub to see the full, always-updated list — that page is the source of truth (menus change over time). The everyday ones:

| Key | Does |
|---|---|
| `?` | Show all shortcuts |
| `/` | Jump to the search box |
| `t` | File finder — type a filename, go straight to it (huge repo saver) |
| `.` (period) | Open the repo in the web code editor (github.dev) — fix a typo without downloading anything |
| `e` | Edit the file you’re viewing (on a file page) |
| `b` | Blame view — who changed each line, and when |
| `y` | Permalink to this exact version of the file |
| `w` | Switch branch/tag popup |
| `g` then `i` / `g` then `p` | Go to Issues / Pull Requests |
| `Ctrl+Enter` | Submit a comment/PR description from the box |

## 3) 🔎 Search like an engineer (copy-paste patterns)
GitHub’s box understands operators — tiny words with colons:

```
repo:pardieernest01-ship-it/Git-Vscode extension:md        files of a type, one repo
"exact phrase"                                              words in exact order
is:pr is:open label:bug                                     open PRs labelled bug
path:02-software-development                                code inside a folder
language:javascript stars:>1000                             big popular JS repos
created:>2025-01-01                                         newer than a date
```

## 4) 🛠️ The engineer workflow (the loop professionals repeat)
1. **Issue = a todo card.** Open an Issue with a clear title (“Add wipe button”) before coding. It’s your memory *and* your plan.
2. **Branch = a safe copy.** `fix/wipe-button`, `feat/export-watch`… never tinker straight on `main`.
3. **Small commits, honest messages.** “Add ClearMind delete-all-data button” — one change per commit tells the story (see our History tab).
4. **Draft PR early.** Opens the conversation while work continues; CI runs automatically.
5. **Checks green → review the diff → merge (Squash).** Squash = many small commits become one clean entry on `main`. Then delete the branch.
6. **Close the loop:** in the PR write `Fixes #12` — GitHub auto-closes that Issue on merge. *Magic, but documented magic.*
7. **Releases:** tag a version (`v1.0.0`) with short release notes when something is “ready to show”.

Extras professionals use: **Labels** (bug/enhancement), **Milestones** (v1 goals), **Projects board** (kanban: To do → Doing → Done), **Pinned repos** on your profile, **Star lists** to save interesting projects privately.

On your own PC later, the **`gh` command** does all this from a terminal: `gh pr list`, `gh pr checks`, `gh issue create`, `gh repo clone OWNER/REPO`. (Here in Arena, I run these for you — same engine.)

## 5) 🔐 URL safety — links can carry keys; treat them like keys
- **Never** put a password/token in a URL (`?token=...`) or paste it into chat. If a link contains a long random token, anyone holding it can often use it — that includes ChatGPT/Arena **24-hour download links** and signed file links.
- A **private** repo URL shows `404` to strangers; a **public** repo URL (like ours) is visible to the whole world — filenames and contents included. Choose deliberately.
- Commit history is forever: deleting a file later does **not** erase old commits. That’s why secrets prevention (`.gitignore` + CI secret scan, folder `08`) matters *before* the first commit.
- Account locks: **2FA/passkey on**, recovery codes printed/stored offline, tokens fine-grained (one repo, expiry date), SSH keys with a passphrase. Revoke instantly if anything leaks.
- **Watch out for** look-alike URLs (`github-login.example.com`) — always check the name *after* `github.com/`. Type it yourself for sensitive pages (Settings → Security).

## 6) 🌍 The 3 places your files can live (don’t mix them up)
| Place | Who can see it? | Good for |
|---|---|---|
| **Your PC vault** (private folder, backed up) | Only you | Originals: ChatGPT ZIPs, filled registries, journals, keys |
| **Arena workspace** (cloud sandbox for our sessions) | Arena + the AI model serving you, per Arena’s Privacy Policy | Working copies we process together — never put passwords/keys/API keys here |
| **Public GitHub repo** (this repo) | The whole internet | Code, templates, guides, redacted summaries, fake examples only |

**Bridge rule:** only *reviewed, redacted* things travel vault → public. (See [`../08-ai-safety-and-privacy/AUTOMATION-AND-AI-DELEGATION.md`](../08-ai-safety-and-privacy/AUTOMATION-AND-AI-DELEGATION.md).)

> 🧭 **“Where am I?” habit:** glance at the URL, read it left→right (owner / repo / page / branch / file), and you’ll always know where you stand — like reading street signs. That’s the whole trick. Everything else is walking.
