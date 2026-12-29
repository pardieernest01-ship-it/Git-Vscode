# 🎙️ Open Ultron — Researched & Judged (for Eddie-Addie, Ghana, Intel N95)

> You saw the viral video (“Forget Jarvis… just say Ultron… free… set up in 30 seconds”) and asked the right questions:
> *Is it helpful? Can I customise it? Will it understand Ghanaian English? Where do my files/data go — could they reach an outside third party?*
> **Short answer: real and promising, but brand-new, powerful, and NOT a 30-second install. Trial it like a loaded tool — supervised, locked-down, no vault connected — or build your own smaller companion step by step (plan at the bottom).**

## 🔍 Claim vs Fact (checked 29 Dec 2026)
| Video claim | What verification shows |
|---|---|
| “Built by Stanford researchers” | **Half-true.** The *underlying* OpenJarvis framework is from Stanford's Hazy Research / Scaling Intelligence Lab. The Ultron voice layer is by an individual developer (GitHub: `codeWithNitish01`, Nitish Singh). Stanford ≠ the app's author. |
| “Ben Gusberg, Stanford founder, $4m raised” | Ben Gusberg is a real social-media AI founder persona, but **no evidence links him as Open Ultron's creator** — reposts credit the GitHub repo above. Treat founder-story pitches as marketing, not proof. |
| “Completely free” | **Mostly true:** Apache-2.0 open source; free NVIDIA/OpenRouter tiers or local Ollama. Costs you: **data bundle for downloads** (Python/Node packages + speech/brain models = several GB — do it on Wi-Fi/off-peak), your time, and key accounts if you choose cloud brains. |
| “Set up in 30 seconds” | **No.** Clone repo, install `uv` + Node 22 + Python 3.11–13 (+ optional Ollama/Rust), download models, voice enrolment, optional API keys. Budget an evening, supervised — not 30 seconds, and never by pasting a mystery URL into an AI to auto-install (the video's method — **do not do that with any tool, ever**). |
| “Runs your whole computer” | True in Pilot mode (mouse/keyboard control) — which is exactly why it needs locks. It claims approval gates before send/delete/buy/install, Esc-Esc/mouse-takeover stop, and refuses to type passwords/cards. |

Repo facts (GitHub API, today): `github.com/codeWithNitish01/OpenUltron` — created **28 Nov 2026** (about a month old!), ~6,000 stars, Apache-2.0, latest release v1.1.0 (13 Dec), actively pushed, 131 open issues. **New + viral + fast-moving = expect rough edges.** Beware look-alike forks with 0 stars — install *only* from that repo, *only* a tagged release, never a random ZIP/APK link.

## 🗺️ Where your data goes (project-reported; code is open for anyone to audit — claims ≠ independent audit yet)
**Stays on your PC (their design):** wake word (“Ultron”) listening · speech-to-text (faster-whisper) · your voiceprint (local file in `~/.openjarvis`, three enrolment phrases) · screen-reading vision (local model) · servers bound to localhost only (127.0.0.1) · telemetry/leaderboard/update pings disabled · secret redaction (keys/OTPs/cards scrubbed before reaching a cloud model) · your name swapped back in locally after replies.

**Leaves your PC only if you switch those features ON:**
| Feature | What leaves | To whom |
|---|---|---|
| Cloud brain (free default) | **Text** of your request (+ tool results, redacted) | NVIDIA / OpenRouter free models — their retention/logging rules apply; or Gemini/OpenAI/Claude if you add those keys |
| Web search / weather / news | Your search question | Search provider |
| Gmail read/draft · Google Calendar | Email/calendar content needed for the task | Google + the brain model |
| Telegram voice notes | Voice note + text | Telegram |
| Edge (Microsoft) neural voice | The reply **text** spoken aloud | Microsoft — ⚠️ choose offline **SAPI** voice for privacy |
| Android phone app (APK) | As above + your keys on phone; installs **outside Play Store** (Play Protect will warn) | Same providers; sideloading risk on your main phone |

**Keys warning:** cloud keys live in a plaintext file (`~/.openjarvis/cloud-keys.env`). Whoever uses your unlocked laptop can read them. Free-tier keys only for trials; revoke instantly if anything smells wrong. **Pilot mode drives your real mouse/keyboard with your real permissions** — on the same user account as your vault, that is maximum blast radius. Their safety gates help, but gates are code, and code has bugs.

## 🗣️ Will it understand Ghanaian English? (honest answer)
- **Ghanaian-accented English: reasonably yes.** Whisper-family speech recognition (what faster-whisper uses) handles Ghanaian English accents at roughly **85% accuracy / 15–20% word-error on clear audio** — good in a quiet room with a close mic, shakier with market noise, fans, or TV behind you. Expect occasional place/name slips (Osu, Kumasi, names) — pick simple command phrasing, repeat once, move on.
- **Twi (and Ga/Ewe): not reliably today.** Whisper does not officially support Twi well — natural-speed Twi word-error is **35–60%+**, and Twi–English code-switching (“Me pɛ sɛ…” mid-sentence) breaks most models. Community Akan-tuned Whisper models exist (research projects), but they are **not** plug-and-play inside Ultron today. Practical rule: **speak English commands; type Twi when it matters.** A future custom build could swap in an Akan model — Phase 3 dream, not Phase 1.
- **Wake word:** “Ultron” is short and distinct — good. Voice-ID enrolment (3 phrases) helps it ignore TV/other voices — do it in your normal speaking voice.
- Test script for your first trial (quiet room, headset if possible): “Ultron, what time is it?” · “Open my notes” · “Remind me to call… at 4pm” · “What's the weather in Accra?” Notice errors; Ghanaian names are the stress test.

## 💻 Fit for your N95 laptop
- Needs: Python 3.11–13, `uv`, Node.js 22+, mic; Ollama optional; Rust only for an optional native extra. Speech-to-text runs on CPU (no GPU needed).
- **Local brain reality on N95:** their default local fallback is a 2B model “runs on a 4 GB GPU” — on your CPU-only integrated graphics it will answer, but **slowly** (seconds-plus per reply). The glowing orb HUD + always-listening wake word also sip CPU/battery all day. Trial plugged into power.
- **Data bundle reality:** first install + models can be several GB. Use Wi-Fi/off-peak only; check sizes before downloading.

## 🧪 Safe trial protocol (if you trial — in this order, no shortcuts)
1. ☐ Download **only** tagged release from `github.com/codeWithNitish01/OpenUltron`; verify repo name/owner letter-by-letter. No APK on your Samsung yet.
2. ☐ During trial: vault drive **unplugged/disconnected**, scanner reports closed, browser separate profile, **Pilot OFF**, Gmail/Calendar/Telegram/screen-reading **OFF**, voice = offline SAPI, brain = local Ollama only (no keys yet), confirmation gates ON.
3. ☐ Mic push-to-talk where possible; enrol your voice; run the Ghanaian-English test script; watch Task Manager CPU/RAM.
4. ☐ One week of harmless jobs only (time, reminders, opening apps, summarising *fake* text). Any surprise behaviour → quit, revoke, tell me what happened.
5. ☐ Only then consider: free cloud brain for speed (text-only, remember it leaves), one integration at a time, keys scoped/revocable.

## 🎛️ Can you customise it for Ghana/your life?
Yes — that's its point: open source (Apache-2.0), choose brain (local/free/paid), voice, look, tools on/off, memory, plus **skills** (OpenJarvis building blocks) if you learn to code them. Ghana-ready ideas: Accra weather/news defaults · “open ClearMind” · fellowship-deadline reminders · Twi phrase *text* commands (typed) · reading your planner aloud. Custom wake behaviour/commands = code work — perfect later projects for your software path, with me reviewing diffs.

## 🌱 Your bigger dream: build *your own* AI companion (the Iron-Man itch — honoured safely)
You told me you've been struggling to build your own chatbot/companion. Don't buy someone else's whole-computer keys to your life — **grow your own in safe rings:**
- **Ring 1 (now, fits N95 today):** push-to-talk button in your own web app (like ClearMind) → browser speech-to-text → a *fixed small set* of safe actions (open planner, add reminder, dictate a note). No file deletion, no email sending, no Pilot.
- **Ring 2:** local small Whisper (Ghanaian-English tuned by *your* corrections log) + tiny local brain for drafts from your templates. Verify every action.
- **Ring 3 (much later):** custom skills, Accra defaults, maybe an Akan speech model swap — with CI tests and your approval gates, exactly like our repo loop.

**Verdict:** Open Ultron = exciting, legitimately open, thoughtfully locked-down *on paper*, one month old. Respect it like a powerful apprentice: supervised trial later if you wish — or better, let it *inspire* Ring 1 of your own companion, built your way, for Ghana, under your keys. Either way: **no mystery URLs, no 30-second installs, no vault near voice-controlled clicks.** 🛡️🎙️

Sources: GitHub repos `codeWithNitish01/OpenUltron` (README, releases, voice-assistant docs) via search/API 29 Dec 2026 · Stanford OpenJarvis credit lines in-repo · Ghana ASR accuracy reporting (Whisper/Twi studies, 2026). Project privacy claims are *theirs* until independently audited — code is open for that audit.
