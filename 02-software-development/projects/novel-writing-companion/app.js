/* Novel Writing Companion — characters, chapters, word goal & story sparks.
   All data saves on this device (localStorage). */

const CHARS_KEY = "novel-companion-characters-v1";
const CHAPS_KEY = "novel-companion-chapters-v1";
const WORDS_KEY = "novel-companion-words-v1";
const NOTES_KEY = "novel-companion-notes-v1";

const $ = function (id) { return document.getElementById(id); };

function loadJSON(key, fallback) {
  try { const raw = localStorage.getItem(key); return raw ? JSON.parse(raw) : fallback; }
  catch (e) { return fallback; }
}
function saveJSON(key, value) { localStorage.setItem(key, JSON.stringify(value)); }
function createEl(tag, className, text) {
  const el = document.createElement(tag);
  if (className) el.className = className;
  if (text !== undefined) el.textContent = text;
  return el;
}

/* ---------- Word goal ---------- */
let wordData = loadJSON(WORDS_KEY, { goal: 250, today: 0, total: 0, lastDay: "" });
function todayISO() {
  const d = new Date();
  return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
}
if (wordData.lastDay !== todayISO()) { wordData.today = 0; wordData.lastDay = todayISO(); }

function renderWords() {
  $("goalInput").value = wordData.goal;
  $("todayWordsInput").value = wordData.today;
  $("totalWords").textContent = wordData.total.toLocaleString();
  const pct = wordData.goal > 0 ? Math.min(100, Math.round((wordData.today / wordData.goal) * 100)) : 0;
  $("wordFill").style.width = pct + "%";
  const msg = $("wordMsg");
  if (wordData.today === 0) msg.textContent = "Write your first sentence — the rest follows. 🌱";
  else if (wordData.today < wordData.goal) msg.textContent = (wordData.goal - wordData.today) + " words to go. Keep going — messy counts! ✍️";
  else msg.textContent = "Goal reached (" + pct + "%). 🎉 Stop here proudly, or gift yourself 50 bonus words.";
}
$("saveGoalBtn").addEventListener("click", function () {
  const prevToday = wordData.today;
  wordData.goal = Math.max(10, parseInt($("goalInput").value, 10) || 250);
  const newToday = Math.max(0, parseInt($("todayWordsInput").value, 10) || 0);
  wordData.total += (newToday - prevToday);
  if (wordData.total < 0) wordData.total = 0;
  wordData.today = newToday; wordData.lastDay = todayISO();
  saveJSON(WORDS_KEY, wordData); renderWords();
});

/* ---------- Story sparks ---------- */
const SPARKS = {
  characters: [
    "a shy apprentice tailor who jokes to hide her fear of disappointing her mother",
    "an old fisherman who secretly teaches himself to read at night",
    "a tro-tro conductor who remembers every passenger's name",
    "a university student back home for vacation, who dreads telling his father the truth",
    "a market woman who funds three nieces through school — and hides one secret debt",
    "a young nurse torn between a job abroad and the clinic that raised her",
    "a drummer whose loud practice is driving the whole compound house mad"
  ],
  settings: [
    "a rainy evening in Accra, zinc roofs drumming, streets turning to rivers",
    "Makola Market at dawn — shouting, colours, scales clinking",
    "a compound house veranda where three generations share one television",
    "a lorry station at 5 a.m., voices calling destinations like songs",
    "a small-town classroom after hours, one borrowed laptop glowing",
    "a chop bar where the jollof arguments are a daily sport"
  ],
  troubles: [
    "discovers a lost phone — and the exam results it holds",
    "receives a letter in a dead grandmother's handwriting",
    "must choose between family duty and a once-in-a-lifetime chance",
    "owes money to the wrong person, due on Friday",
    "keeps meeting the same stranger on the same tro-tro route",
    "promised to keep a secret that is now hurting someone she loves"
  ],
  twists: [
    "the rival turns out to be the helper she least expected",
    "the 'stranger' knew her grandmother — and brings news that changes everything",
    "she succeeds… but the price is higher than the reward",
    "the smallest, quietest character makes the bravest decision",
    "a power cut forces honesty from the whole neighbourhood by candlelight",
    "Friday's anonymous flowers finally get a watcher — and a face"
  ]
};
function pick(arr) { return arr[Math.floor(Math.random() * arr.length)]; }
$("promptBtn").addEventListener("click", function () {
  const text = "Meet " + pick(SPARKS.characters) + ". Place them in " + pick(SPARKS.settings) +
    ". Trouble arrives: they " + pick(SPARKS.troubles) + ". By the end, " + pick(SPARKS.twists) + ".";
  $("promptBox").textContent = text;
});

/* ---------- Characters ---------- */
let characters = loadJSON(CHARS_KEY, []);
function renderCharacters() {
  const grid = $("charGrid");
  grid.innerHTML = "";
  $("charEmpty").style.display = characters.length ? "none" : "block";
  characters.forEach(function (c) {
    const card = createEl("div", "char-card");
    const del = createEl("button", "char-del", "🗑");
    del.type = "button"; del.title = "Delete character";
    del.addEventListener("click", function () {
      characters = characters.filter(function (x) { return x.id !== c.id; });
      saveJSON(CHARS_KEY, characters); renderCharacters();
    });
    card.appendChild(del);
    card.appendChild(createEl("span", "char-role", c.role));
    card.appendChild(createEl("h3", null, c.name));
    if (c.trait) card.appendChild(createEl("p", null, "✨ " + c.trait));
    if (c.goal) card.appendChild(createEl("p", null, "🎯 " + c.goal));
    grid.appendChild(card);
  });
}
$("charForm").addEventListener("submit", function (e) {
  e.preventDefault();
  characters.unshift({
    id: Date.now(), name: $("charName").value.trim(), role: $("charRole").value,
    trait: $("charTrait").value.trim(), goal: $("charGoal").value.trim()
  });
  saveJSON(CHARS_KEY, characters); renderCharacters();
  $("charForm").reset();
});

/* ---------- Chapters ---------- */
let chapters = loadJSON(CHAPS_KEY, []);
function renderChapters() {
  const list = $("chapList");
  list.innerHTML = "";
  $("chapEmpty").style.display = chapters.length ? "none" : "block";
  const sorted = chapters.slice().sort(function (a, b) { return a.num - b.num; });
  sorted.forEach(function (ch) {
    const li = createEl("li");
    const left = createEl("div");
    left.appendChild(createEl("strong", null, "Chapter " + ch.num + " — " + ch.title));
    const meta = createEl("span", "chap-meta", "Status: " + ch.status);
    left.appendChild(meta);
    const right = createEl("div");
    right.appendChild(createEl("span", "chap-status", ch.status));
    const del = createEl("button", "chap-del", " 🗑");
    del.type = "button"; del.title = "Delete chapter";
    del.addEventListener("click", function () {
      chapters = chapters.filter(function (x) { return x.id !== ch.id; });
      saveJSON(CHAPS_KEY, chapters); renderChapters();
    });
    right.appendChild(del);
    li.append(left, right);
    list.appendChild(li);
  });
}
$("chapForm").addEventListener("submit", function (e) {
  e.preventDefault();
  chapters.push({
    id: Date.now(), num: parseInt($("chapNum").value, 10) || chapters.length + 1,
    title: $("chapTitle").value.trim(), status: $("chapStatus").value
  });
  chapters.sort(function (a, b) { return a.num - b.num; });
  saveJSON(CHAPS_KEY, chapters); renderChapters();
  $("chapNum").value = chapters.length + 1;
  $("chapTitle").value = ""; $("chapTitle").focus();
});

/* ---------- Notes ---------- */
$("notesInput").value = localStorage.getItem(NOTES_KEY) || "";
$("saveNotesBtn").addEventListener("click", function () {
  localStorage.setItem(NOTES_KEY, $("notesInput").value);
  $("notesSaved").textContent = "Saved ✓ Tomorrow-you knows exactly where to start.";
});

/* Init */
saveJSON(WORDS_KEY, wordData);
renderWords(); renderCharacters(); renderChapters();
