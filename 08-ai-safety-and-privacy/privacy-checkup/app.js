/* Privacy Checkup — checklists (localStorage), traffic-light helper, local redactor.
   IMPORTANT: this page sends nothing anywhere. The redactor runs 100% in your browser. */

const STORE_KEY = "privacy-checkup-v1";
const $ = function (id) { return document.getElementById(id); };

/* ---------- Traffic light ---------- */
const SHARE_CASES = [
  { id: "general", label: "🧠 General question / recipe / study help", level: "green", title: "🟢 GREEN — go ahead",
    body: "General knowledge, recipes, explanations, brainstorming with fake/sample details.<br><strong>Safer wording:</strong> <code>Explain loops using a cooking example for a beginner.</code>" },
  { id: "draft", label: "✍️ Draft message with real names & schedules", level: "amber", title: "🟡 AMBER — redact first",
    body: "Replace names with roles and details with placeholders, then restore them in your own document.<br><strong>Safer wording:</strong> <code>Rewrite this politely: ‘Dear [Class Teacher], please note [Student A] will be absent on [date] because…’</code>" },
  { id: "emotional", label: "💚 Emotional/family story naming real people", level: "amber", title: "🟡 AMBER — roles only, humans first",
    body: "Use roles (‘my brother’, ‘a parent’) — no surnames, schools, health details or photos of others. AI is a notebook, not a counsellor: talk to a trusted human/professional for real support.<br><strong>Safer wording:</strong> <code>How can a person gently start a hard conversation with a family member, in general terms?</code>" },
  { id: "screenshot", label: "📸 Screenshot with names, emails, faces", level: "amber", title: "🟡 AMBER — crop & mask first",
    body: "Crop to only the needed part. Hide faces, emails, account names. Better: copy the relevant text and redact it below.<br><strong>Safer:</strong> paste text (not image) after masking with the redactor." },
  { id: "secrets", label: "🔑 Password / API key / PIN / login code", level: "red", title: "🔴 RED — never paste this",
    body: "Stop. Do not put house keys in a chat window. If a key leaked, revoke & replace it in the provider dashboard immediately, then change passwords.<br><strong>Ask instead (no secret):</strong> <code>Where is the ‘reset API key’ button in this dashboard? (describe steps generally)</code>" },
  { id: "ids", label: "🪪 ID/bank/medical details (yours or others’)", level: "red", title: "🔴 RED — keep out of AI chats",
    body: "Ghana Card, passport, bank/mobile-money numbers, medical records tied to a name: use official/institutional channels only.<br><strong>Ask generally:</strong> <code>What documents are usually required to enrol at a clinic? (no personal details)</code>" },
  { id: "children", label: "👶 Private details/photos of children", level: "red", title: "🔴 RED — protect the little ones",
    body: "Children cannot consent like adults. Keep names, schools, photos, health and family details out of AI chats and tests.<br><strong>Ask generally:</strong> <code>Give me a fun week-long reading challenge for a 10-year-old (no names needed).</code>" },
  { id: "code", label: "💻 Code with only fake/sample data", level: "green", title: "🟢 GREEN — good practice",
    body: "Share small snippets with fake names/numbers. Remove keys from files first, work on a copy/branch, and review AI changes.<br><strong>Safe snippet:</strong> <code>const user = { name: &quot;Efua&quot;, score: 10 };</code>" }
];

const shareGrid = $("shareGrid");
SHARE_CASES.forEach(function (c) {
  const btn = document.createElement("button");
  btn.type = "button"; btn.className = "share-btn"; btn.textContent = c.label;
  btn.setAttribute("role", "radio"); btn.setAttribute("aria-checked", "false");
  btn.addEventListener("click", function () {
    document.querySelectorAll(".share-btn").forEach(function (b) { b.classList.remove("on"); b.setAttribute("aria-checked", "false"); });
    btn.classList.add("on"); btn.setAttribute("aria-checked", "true");
    const box = $("shareAdvice");
    box.hidden = false;
    box.className = "advice " + c.level;
    box.innerHTML = "";
    const h = document.createElement("h3"); h.textContent = c.title;
    const p = document.createElement("p");
    // Build advice safely with DOM nodes (no innerHTML with content):
    // tokenise the authored <br>/<strong>/<code> markup into real elements.
    let current = p;
    c.body.split(/(<br>|<strong>|<\/strong>|<code>|<\/code>)/g).forEach(function (tok) {
      if (tok === "<br>") { p.appendChild(document.createElement("br")); }
      else if (tok === "<strong>") { const s = document.createElement("strong"); p.appendChild(s); current = s; }
      else if (tok === "<code>") { const s = document.createElement("code"); p.appendChild(s); current = s; }
      else if (tok === "</strong>" || tok === "</code>") { current = p; }
      else if (tok) {
        const decoded = tok.replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&amp;/g, "&");
        current.appendChild(document.createTextNode(decoded));
      }
    });
    box.append(h, p);
  });
  shareGrid.appendChild(btn);
});

/* ---------- Local redactor ---------- */
function redact(text) {
  return text
    .replace(/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/g, "[EMAIL REMOVED]")
    .replace(/\+?\d[\d\s\-()]{6,}\d/g, function (m) {
      const digits = m.replace(/\D/g, "");
      return digits.length >= 7 ? "[NUMBER REMOVED]" : m;
    });
}
$("redactBtn").addEventListener("click", function () {
  $("redactOutput").value = redact($("redactInput").value);
});
$("copyBtn").addEventListener("click", function () {
  const out = $("redactOutput");
  if (!out.value) { $("copyMsg").textContent = "Mask something first ✂️"; return; }
  out.select();
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(out.value).then(function () {
      $("copyMsg").textContent = "Copied ✓ Now read it once more before pasting anywhere.";
    }).catch(function () { $("copyMsg").textContent = "Select the masked text and press Ctrl+C / long-press copy."; });
  } else {
    document.execCommand("copy");
    $("copyMsg").textContent = "Copied ✓ Now read it once more before pasting anywhere.";
  }
});

/* ---------- Provider checklists ---------- */
const CHECKLISTS = [
  { title: "🌐 Every account (do once)", items: [
    "Unique password for email, Google, GitHub, ChatGPT, Claude (password manager helps!)",
    "Two-step verification / passkey ON — email account first",
    "Official apps & websites only (beware look-alike ‘free AI’ apps & fake login pages)",
    "Phone lock screen + automatic updates ON",
    "Checked recent devices/sessions; signed out anything unknown"
  ]},
  { title: "💬 ChatGPT (OpenAI)", items: [
    "Settings → Data controls → ‘Improve the model for everyone’ OFF",
    "Use Temporary Chat for sensitive topics",
    "Reviewed Memory (Settings → Personalization); deleted unwanted memories",
    "Deleted old shared links I no longer need",
    "Exported my data once to see what is stored (kept private)"
  ]},
  { title: "🟠 Claude (Anthropic)", items: [
    "Settings → Privacy → ‘Help improve our AI models’ OFF",
    "Use Incognito chats for topics I don’t want used for improvement",
    "Avoid thumbs feedback on sensitive chats",
    "I don’t paste raw private Drive/email content into chats"
  ]},
  { title: "🔵 Gemini (Google)", items: [
    "History/Keep Activity OFF (or Chat content training OFF) + shortest auto-delete",
    "Temporary chats for sensitive one-offs",
    "Connected Apps (Gmail/Drive/Photos) disconnected unless truly needed",
    "Deleted old Gemini activity I no longer need",
    "Google Account protected: passkey/2-step + unique password"
  ]},
  { title: "🔀 OpenRouter + 💻 OpenCode + 🟢 NVIDIA endpoints", items: [
    "OpenRouter: providers-that-train NOT allowed; input/output logging OFF",
    "I choose Zero Data Retention (ZDR) endpoints where available & check model-page policy",
    "API keys live in .env (never in code/chats/GitHub); .env is gitignored",
    "OpenCode: only on copies/branches; I review every AI change before accepting",
    "I never paste passwords/keys/IDs into any AI chat — redact first"
  ]}
];

let done = {};
try { done = JSON.parse(localStorage.getItem(STORE_KEY) || "{}"); } catch (e) { done = {}; }
let totalItems = 0;

const box = $("checklists");
CHECKLISTS.forEach(function (group, gi) {
  const wrap = document.createElement("div");
  wrap.className = "check-group";
  const h = document.createElement("h3"); h.textContent = group.title;
  wrap.appendChild(h);
  group.items.forEach(function (text, ii) {
    totalItems++;
    const key = gi + "-" + ii;
    const label = document.createElement("label");
    label.className = "check-item" + (done[key] ? " done" : "");
    const cb = document.createElement("input");
    cb.type = "checkbox"; cb.checked = !!done[key];
    const span = document.createElement("span"); span.textContent = text;
    cb.addEventListener("change", function () {
      done[key] = cb.checked;
      localStorage.setItem(STORE_KEY, JSON.stringify(done));
      label.classList.toggle("done", cb.checked);
      updateProgress();
    });
    label.append(cb, span);
    wrap.appendChild(label);
  });
  box.appendChild(wrap);
});

function updateProgress() {
  const count = Object.values(done).filter(Boolean).length;
  const pct = totalItems ? Math.round((count / totalItems) * 100) : 0;
  $("progressFill").style.width = pct + "%";
  $("progressText").textContent = count + " of " + totalItems + " safety checks done (" + pct + "%)" +
    (pct === 100 ? " — excellent! Re-check every few months; settings change. 🛡️" : "");
}
updateProgress();
