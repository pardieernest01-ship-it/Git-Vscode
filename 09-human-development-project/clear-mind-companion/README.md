# 🧭 ClearMind Companion

Your day-to-day helper for **memory, decisions, emotions, and vision** —
the four things you asked for. Everything saves on your device only.

## Open it
Double-click `index.html`. No account, no internet needed.

## The four sections
- ☀️ **Today** — one big focus, energy/mood check-in, brain-dump list
- 📥 **Export Watch** — track ChatGPT exports by account *code only* (E01…): requested date, status, and the 24-hour-link warning. Never type emails/passwords here
- 🧭 **Decision Lab** — score up to 3 options (Mission · Family/Health · Money/Time · Confidence · Reversibility), see a gentle “lean”, then record *your* decision + first step + review date. **The numbers advise; you decide.**
- 💚 **Heart Check** — tap feelings, write the unspoken sentence, name your need, choose one tiny care action
- 🌍 **Vision Anchor** — your editable promises (“prepare myself first…”), one tap away when life gets loud

## Privacy promise of this app
Data stays in your browser (`localStorage`) — nothing is sent anywhere.
Still, keep entries safe: use roles (“my sister”, “a student”), never passwords, ID/bank/medical numbers, or other people’s private details. See `08-ai-safety-and-privacy/`.

## Pair with paper
Templates in `01-daily-system/` and the decision one-pager in
`../DAILY-TOOLS-AND-DECISIONS.md` mirror every section here.

## Developer notes (what to learn)
- One-state pattern: a single `state` object saved/loaded as JSON
- Score calculation with `querySelectorAll` + clamping (1–5)
- Toggle chips, dynamic lists, localStorage persistence
- Exercises: add a 4th criterion row; add “weekly reviews” list; emoji-free feelings for wide screens.
