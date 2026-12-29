# 🔐 Provider Safety Checklist — ChatGPT · Claude · Gemini · OpenRouter · OpenCode · NVIDIA models

> Checked against official provider help pages on **29 Dec 2026**. Menus change —
> if a label differs, search the app’s Settings for the words in *italics*.
> Golden rule for **every** provider: official app/site only, strong unique password + 2-step verification, redact private details, turn training/input-use OFF where offered.

---

## 💬 ChatGPT (OpenAI)
- [ ] **Settings → Data controls →** turn OFF *“Improve the model for everyone”* (stops new chats being used for training). Source: OpenAI Data Controls FAQ (help.openai.com).
- [ ] For sensitive questions use **Temporary Chat** (not saved to history, not used for training; copies may be kept up to 30 days for safety).
- [ ] **Settings → Personalization:** review Memory; delete memories you don’t want kept.
- [ ] Review/delete old **shared links**. Never share a link containing private material.
- [ ] **Settings → Data controls → Export data** — download your data once to see what is stored; keep the file private.
- [ ] Delete old chats you no longer need (deletion ≠ instant erasure everywhere — redact first, always).

## 🟠 Claude (Anthropic)
- [ ] **Settings → Privacy →** turn OFF *“Help improve our AI models”* (consumer plans). Anthropic: turning it off stops future chats/coding sessions being used for training; deleted chats are removed from back-end within 30 days.
- [ ] Use **Incognito chats** for anything you don’t want used to improve Claude.
- [ ] Avoid 👍/👎 feedback on sensitive chats (feedback conversations may be stored up to 5 years in de-identified form).
- [ ] Don’t paste raw private connector content (Drive/email) into chats — copies inside a chat become chat content.

## 🔵 Gemini (Google) — read the news-check doc too
- [ ] **Gemini Apps Activity / History:** turn OFF *History (Keep Activity)*, or at minimum turn OFF *Chat content including text & attachments* for training; check the separate audio/Gemini Live setting too. Set auto-delete to the shortest period you are comfortable with (3 months).
- [ ] Use **temporary chats** for one-off sensitive questions.
- [ ] **Disconnect Connected Apps** you don’t actively need (Gmail, Drive, Photos, Calendar…). Connecting them lets Gemini use that data to personalise — and Google’s Oct 2026 policy update says data you *choose* to make available via Personal Intelligence may be used for personalised ads. Default = NOT connected. Keep it that way unless you understand the trade-off.
- [ ] Delete Gemini activity you no longer need. ⚠️ Honest limit: chats **human reviewers already reviewed** are retained up to 3 years even after you delete history — another reason to redact *before* typing.
- [ ] Google states: “We do not sell your personal information to anyone.” The real risks are training use, human review, connected-app data, and account takeover — all covered by the steps above + 2-step verification on your Google Account.

## 🔀 OpenRouter (router to many model providers)
Think of OpenRouter as a **post office**: your prompt travels through OpenRouter *and* the model provider you chose. Each provider has its own retention/training policy.
- [ ] In **Privacy settings:** do NOT allow routing to providers that train on your data; keep **Private Input & Output Logging OFF**; do NOT enable “OpenRouter Use of Inputs/Outputs” (the 1% discount is not worth your prompts).
- [ ] Prefer **Zero Data Retention (ZDR)** endpoints where available; on model pages, check the provider’s data policy badge before sending anything non-public.
- [ ] Remember: removing a provider’s access later doesn’t erase what an earlier endpoint retained. Choose safe endpoints *first*.

## 💻 OpenCode (AI coding agent in your terminal)
OpenCode sends your prompts — and the code/files it reads — to whichever model provider you connect. The tool is only as private as that provider + your settings.
- [ ] Use it on learning/personal projects first; **never** point it at repos containing secrets, client data, or other people’s private files.
- [ ] Keep API keys in environment variables / secret storage — **never hard-code or commit them** (see DEVELOPER-SECRETS doc). Our repo’s `.gitignore` already blocks `.env` files.
- [ ] Review every AI change before accepting (diffs are your friend); run it in a copy/branch you can undo.
- [ ] Check the connected provider’s retention policy (often the same provider checklists above).

## 🟢 NVIDIA models (e.g. via NVIDIA NIM / build.nvidia.com / OpenRouter endpoints)
- [ ] Treat NVIDIA-hosted endpoints like any other provider: check that endpoint’s stated retention/training policy on its model page before sending non-public prompts/code.
- [ ] Prefer ZDR-labelled endpoints when routing through OpenRouter; keep keys secret; use official NVIDIA/OpenRouter sites only.

---

## 🌐 For every account, everywhere (30 minutes, once)
- [ ] Unique password per service (password manager app helps memory!)
- [ ] Two-step verification / passkey ON — email account first (it resets everything else)
- [ ] Check “recent security activity / devices”; sign out devices you don’t recognise
- [ ] Official apps only (store listing from the real company); beware fake “free GPT” apps & login pages in messages
- [ ] Phone lock screen + app updates ON (updates quietly fix security holes)

## 🚨 If you pasted a secret by mistake
1. **API key/password:** revoke/change it *now* in the provider dashboard; assume it is exposed.
2. Delete the chat/conversation and any share links; turn training off.
3. Check account sessions/devices; change that password everywhere it was reused.
4. If it was someone else’s data: tell them honestly, quickly. Leaders repair fast.
