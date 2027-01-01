/* ClearMind Companion — Today · Decision Lab · Heart Check · Vision Anchor.
   Everything saves locally (localStorage) on this device only. */

const STORE_KEY = "clearmind-companion-v1";
const $ = function (id) { return document.getElementById(id); };

const DEFAULT_VISION =
  "1) Prepare myself first — health, learning, integrity, skills.\n" +
  "2) Serve small and listen well — especially the vulnerable and unheard.\n" +
  "3) Build with others — teachers, disabled leaders, families, youth.\n" +
  "4) Lead with service, culture and dignity — progress, not perfection.";

const FEELINGS = ["😊 Hopeful", "😐 Okay", "😔 Heavy", "😰 Overwhelmed", "😠 Frustrated", "😢 Sad",
  "😟 Worried", "🤲 Grateful", "🌱 Growing", "😴 Tired", "💛 Loved", "🧭 Seeking clarity"];

function todayISO() {
  const d = new Date();
  return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
}
function load() {
  try { return JSON.parse(localStorage.getItem(STORE_KEY) || "null"); } catch (e) { return null; }
}
let state = load() || {
  focus: "", energy: "", mood: "", dump: [], decisions: [], exports: [],
  feelings: [], unspoken: "", need: "", care: "",
  heartDate: "", vision: DEFAULT_VISION
};
/* Older saved states may lack newer fields - fill defaults safely */
if (!Array.isArray(state.exports)) state.exports = [];
if (!Array.isArray(state.dump)) state.dump = [];
if (!Array.isArray(state.decisions)) state.decisions = [];
if (!Array.isArray(state.feelings)) state.feelings = [];
function save() { localStorage.setItem(STORE_KEY, JSON.stringify(state)); }
function createEl(tag, cls, text) {
  const el = document.createElement(tag);
  if (cls) el.className = cls;
  if (text !== undefined) el.textContent = text;
  return el;
}

/* ---------- Today ---------- */
$("focusInput").value = state.focus || "";
$("energySelect").value = state.energy || "";
$("moodSelect").value = state.mood || "";
$("saveFocusBtn").addEventListener("click", function () {
  state.focus = $("focusInput").value.trim(); save();
  flash($("saveFocusBtn"), "Saved ✓");
});
$("saveTodayBtn").addEventListener("click", function () {
  state.focus = $("focusInput").value.trim();
  state.energy = $("energySelect").value;
  state.mood = $("moodSelect").value;
  save(); flash($("saveTodayBtn"), "Check-in saved ✓ Be kind to today’s energy.");
});
function flash(btn, text) {
  const old = btn.textContent; btn.textContent = text;
  setTimeout(function () { btn.textContent = old; }, 1800);
}

function renderDump() {
  const list = $("dumpList"); list.innerHTML = "";
  $("dumpEmpty").style.display = state.dump.length ? "none" : "block";
  state.dump.forEach(function (item) {
    const li = createEl("li", item.done ? "done" : "");
    const cb = document.createElement("input");
    cb.type = "checkbox"; cb.checked = item.done;
    cb.setAttribute("aria-label", "Done: " + item.text);
    cb.addEventListener("change", function () { item.done = cb.checked; save(); renderDump(); });
    const txt = createEl("span", "txt", item.text);
    const del = createEl("button", "del-btn", "🗑"); del.type = "button"; del.title = "Delete";
    del.addEventListener("click", function () {
      state.dump = state.dump.filter(function (x) { return x.id !== item.id; });
      save(); renderDump();
    });
    li.append(cb, txt, del); list.appendChild(li);
  });
}
$("dumpForm").addEventListener("submit", function (e) {
  e.preventDefault();
  const text = $("dumpInput").value.trim(); if (!text) return;
  state.dump.unshift({ id: Date.now(), text: text, done: false });
  $("dumpInput").value = ""; save(); renderDump();
});

/* ---------- Export Watch (ChatGPT accounts by CODE only - never emails/passwords) ---------- */
const EXPORT_STATUSES = ["Not requested", "Requested - watch daily", "Link arrived - download TODAY", "Downloaded & renamed", "Indexed in report"];
function renderExports() {
  const list = $("exportList"); list.innerHTML = "";
  $("exportEmpty").style.display = state.exports.length ? "none" : "block";
  state.exports.forEach(function (ex) {
    const li = createEl("li", "export-item");
    const txtWrap = createEl("div", "txt");
    txtWrap.appendChild(createEl("strong", null, ex.code + (ex.label ? " — " + ex.label : "")));
    const meta = createEl("span", "export-meta",
      "Requested: " + (ex.requested || "—") + " · Status: " + ex.status +
      (ex.status === "Requested - watch daily" ? " · ⏰ check email/spam/SMS daily; link lives 24h after arrival" : ""));
    txtWrap.appendChild(meta);
    const statusSel = document.createElement("select");
    statusSel.setAttribute("aria-label", "Export status for " + ex.code);
    EXPORT_STATUSES.forEach(function (st) {
      const opt = document.createElement("option");
      opt.value = st; opt.textContent = st; if (st === ex.status) opt.selected = true;
      statusSel.appendChild(opt);
    });
    statusSel.addEventListener("change", function () { ex.status = statusSel.value; save(); renderExports(); });
    const dateInp = document.createElement("input");
    dateInp.type = "date"; dateInp.value = ex.requested || "";
    dateInp.setAttribute("aria-label", "Request date for " + ex.code);
    dateInp.addEventListener("change", function () { ex.requested = dateInp.value; save(); renderExports(); });
    const del = createEl("button", "del-btn", "🗑"); del.type = "button"; del.title = "Remove tracker";
    del.addEventListener("click", function () {
      state.exports = state.exports.filter(function (x) { return x.id !== ex.id; });
      save(); renderExports();
    });
    li.append(txtWrap, statusSel, dateInp, del);
    list.appendChild(li);
  });
}
$("exportForm").addEventListener("submit", function (e) {
  e.preventDefault();
  const code = $("exportCodeInput").value.trim().toUpperCase(); if (!code) return;
  state.exports.unshift({
    id: Date.now(), code: code, label: $("exportLabelInput").value.trim(),
    status: "Not requested", requested: ""
  });
  $("exportCodeInput").value = ""; $("exportLabelInput").value = "";
  save(); renderExports();
});

/* ---------- Decision Lab ---------- */
function scoreValue(opt) {
  let total = 0;
  document.querySelectorAll('input[data-opt="' + opt + '"]').forEach(function (inp) {
    let v = parseInt(inp.value, 10);
    if (isNaN(v)) v = 3;
    v = Math.max(1, Math.min(5, v));
    total += v;
  });
  return total; // max 25
}
$("calcBtn").addEventListener("click", function () {
  const names = {
    a: $("optAInput").value.trim() || "Option A",
    b: $("optBInput").value.trim() || "Option B",
    c: $("optCInput").value.trim() || "Option C"
  };
  const scores = { a: scoreValue("a"), b: scoreValue("b"), c: scoreValue("c") };
  const sorted = Object.keys(scores).sort(function (x, y) { return scores[y] - scores[x]; });
  const top = sorted[0];
  const box = $("decisionResult"); box.innerHTML = ""; box.hidden = false;
  const title = createEl("h3", null, "👀 Your scores lean toward: " + names[top] + " (" + scores[top] + "/25)");
  box.appendChild(title);
  const note = createEl("p", null,
    "This is only a mirror of the numbers you entered. Check your heart, your values, and practical realities — then choose. A close score means: slow down, gather one more piece of information, or pick the most reversible step first.");
  box.appendChild(note);
  ["a", "b", "c"].forEach(function (k) {
    const label = createEl("p", null, names[k] + " — " + scores[k] + "/25");
    label.style.marginBottom = "0"; label.style.fontWeight = "600";
    const bar = createEl("div", "lean-bar");
    const fill = createEl("div", "lean-fill");
    fill.style.width = (scores[k] / 25 * 100) + "%";
    bar.appendChild(fill);
    box.append(label, bar);
  });
  if (!$("decisionInput").value.trim() && $("decisionInput") !== document.activeElement) {
    // gentle nudge only
  }
});

function renderDecisions() {
  const list = $("decisionList"); list.innerHTML = "";
  $("decisionEmpty").style.display = state.decisions.length ? "none" : "block";
  state.decisions.forEach(function (d) {
    const li = createEl("li");
    const head = createEl("p");
    const strong = createEl("strong", null, "🧭 " + d.decision);
    head.appendChild(strong);
    li.appendChild(head);
    if (d.chosen) li.appendChild(createEl("p", null, "✅ Chosen: " + d.chosen));
    if (d.nextStep) li.appendChild(createEl("p", null, "👣 First step: " + d.nextStep));
    const meta = createEl("p", null, "📅 Review: " + (d.review || "—") + "  ·  Recorded: " + d.date);
    meta.style.color = "var(--muted)"; meta.style.fontSize = ".88rem";
    li.appendChild(meta);
    const del = createEl("button", "del-btn", "🗑 Delete record"); del.type = "button";
    del.addEventListener("click", function () {
      state.decisions = state.decisions.filter(function (x) { return x.id !== d.id; });
      save(); renderDecisions();
    });
    li.appendChild(del);
    list.appendChild(li);
  });
}
$("saveDecisionBtn").addEventListener("click", function () {
  const decision = $("decisionInput").value.trim();
  const chosen = $("chosenInput").value.trim();
  if (!decision && !chosen) { alert("Write the decision (top) and your choice first — even one line is enough."); return; }
  state.decisions.unshift({
    id: Date.now(), decision: decision || "(untitled decision)", chosen: chosen,
    nextStep: $("nextStepInput").value.trim(), review: $("reviewInput").value, date: todayISO()
  });
  save(); renderDecisions();
  flash($("saveDecisionBtn"), "Recorded ✓ Revisit it on the review date.");
});

/* ---------- Heart Check ---------- */
const chipsBox = $("feelingChips");
FEELINGS.forEach(function (f) {
  const chip = createEl("button", "chip" + (state.feelings.includes(f) ? " on" : ""), f);
  chip.type = "button";
  chip.addEventListener("click", function () {
    if (state.feelings.includes(f)) state.feelings = state.feelings.filter(function (x) { return x !== f; });
    else state.feelings.push(f);
    chip.classList.toggle("on");
    save();
  });
  chipsBox.appendChild(chip);
});
if (state.heartDate === todayISO()) {
  $("unspokenInput").value = state.unspoken || "";
  $("needSelect").value = state.need || "";
  $("careInput").value = state.care || "";
}
$("saveHeartBtn").addEventListener("click", function () {
  state.unspoken = $("unspokenInput").value;
  state.need = $("needSelect").value;
  state.care = $("careInput").value.trim();
  state.heartDate = todayISO();
  save();
  $("heartSaved").textContent = "Saved ✓ Naming it is a brave first step. Honour the need you chose — even 10 minutes of care counts.";
});

/* ---------- Vision Anchor ---------- */
$("visionInput").value = state.vision || DEFAULT_VISION;
$("saveVisionBtn").addEventListener("click", function () {
  state.vision = $("visionInput").value;
  save();
  $("visionSaved").textContent = "Anchor saved ✓ Read it whenever the noise gets loud.";
});

/* ---------- Privacy control: wipe local data ---------- */
$("wipeBtn").addEventListener("click", function () {
  if (!confirm("Delete ALL ClearMind data saved in this browser (focus, dump, decisions, heart check, exports, vision)? This cannot be undone.")) return;
  localStorage.removeItem(STORE_KEY);
  $("wipeMsg").textContent = "Deleted ✓ Reloading a clean copy…";
  setTimeout(function () { window.location.reload(); }, 700);
});

/* ---------- Init ---------- */
$("todayLine").textContent = new Date().toLocaleDateString(undefined, {
  weekday: "long", year: "numeric", month: "long", day: "numeric"
});
save(); renderDump(); renderExports(); renderDecisions();
