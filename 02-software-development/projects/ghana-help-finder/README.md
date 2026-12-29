# 🤝 Ghana Help Finder (Prototype)

A searchable directory prototype of community help: clinics, schools,
food support, jobs/skills, and care for the vulnerable — written in
plain, dignified language, with "what to ask" on every card.

## How to open it
Double-click `index.html`. Try searching "clinic", "sewing"… (sewing won't
match yet — add it!), then tap category & "Helps:" filters.

## ⚠️ Honest prototype note
Starter entries describe **types of resources** (e.g. "District Hospital",
"Community Library") rather than invented real addresses/phone numbers.
That is deliberate: real deployment must list *verified* places with
permission. The warning box on the page says so, gently and clearly.

## What it does
- 🔎 Live search across names, areas, services
- 🏥📚🍲🛠️🤲 Category filters + "who it helps" filters (children, elderly, women, traders/farmers, people with disabilities)
- ➕ Community "add a resource" form (saves on the device; clearly labelled *verify in person*)
- 💬 Every card ends with a practical "Ask: …" line — information *and* confidence

## Path to a real version (your 90-day impact project!)
1. Interview 3 community leaders → verify real places & permission.
2. Replace starter entries with verified ones (name, area, hours, who to ask).
3. Add district filter; consider Twi/Ga/Ewe labels & big-text mode.
4. Pilot in ONE neighbourhood with a printed QR poster at the clinic/market.
   See `07-ghana-impact/project-pitch-template.md`.

## What you'll learn from the code
- **Arrays of objects** as data ("record cards") — the core pattern of all apps
- **Filtering with conditions** (category + audience + search combined)
- **Rendering HTML from data** with safe `textContent`
- **Forms + localStorage** for community additions
