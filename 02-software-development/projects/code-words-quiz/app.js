/* Code Words Quiz — 12 plain-English questions with pictures from everyday life.
   Questions shuffle every game. Best score saves on this device. */

const BEST_KEY = "code-words-quiz-best-v1";

const QUESTIONS = [
  { word: "Variable", q: "What is a variable, in plain words?",
    options: ["A box with a name that holds a value — like a labelled yam container", "A type of computer virus", "The speed of the internet"],
    answer: 0, explain: "A variable is a named container. You put a value inside (yam, name, score) and can change it later." },
  { word: "HTML", q: "HTML is best pictured as…?",
    options: ["The clothes a web page wears", "The bones/structure of a web page", "The muscles that move a page"],
    answer: 1, explain: "HTML = bones: headings, paragraphs, buttons. CSS dresses them; JavaScript moves them." },
  { word: "CSS", q: "What job does CSS do?",
    options: ["Stores user passwords", "Makes pages look good — colours, spacing, fonts (the 'clothes')", "Connects to databases"],
    answer: 1, explain: "CSS is the styling. Same HTML bones can wear many outfits." },
  { word: "JavaScript", q: "JavaScript's superpower is…?",
    options: ["Making pages react to clicks & typing (the 'muscles')", "Printing pages", "Charging phones"],
    answer: 0, explain: "JavaScript makes pages DO things: buttons respond, lists update, games run." },
  { word: "Function", q: "A function is like…?",
    options: ["A recipe you can cook again and again", "A one-time password", "A screen brightness setting"],
    answer: 0, explain: "Give the recipe ingredients (input), it follows steps, gives output. Reuse forever." },
  { word: "Loop", q: "A loop in code means…?",
    options: ["The code is broken forever", "Repeat the same instructions many times — like singing the chorus again", "A road that goes in circles only"],
    answer: 1, explain: "Computers never tire of repeats. 'Do this 100 times' is one line of loop code." },
  { word: "Bug & Debug", q: "A 'bug' in code is…?",
    options: ["A real insect in the computer", "A mistake causing wrong behaviour; fixing it is 'debugging' (finding the typo)", "A helpful feature"],
    answer: 1, explain: "Bugs are like typos in a recipe. Debugging = hunting the typo step by step. Everyone meets bugs — that IS programming." },
  { word: "Frontend / Backend", q: "Frontend vs backend?",
    options: ["Frontend = shop front people see; backend = storeroom working behind the scenes", "Two types of phone chargers", "Frontend is older than backend, always"],
    answer: 0, explain: "Customers see the front. The storeroom stores & prepares things quietly. Apps have both sides." },
  { word: "Database", q: "A database is best pictured as…?",
    options: ["A well-labelled filing cabinet for an app's data", "A swimming pool of information", "A type of keyboard"],
    answer: 0, explain: "Data lives in labelled drawers (tables) so the app can find any record in a blink." },
  { word: "API", q: "An API is like a…?",
    options: ["Waiter taking orders between your table and the kitchen", "Secret password only developers know", "A faster internet cable"],
    answer: 0, explain: "You ask the waiter; the kitchen (another system) sends food back. APIs let programs order from each other politely." },
  { word: "Git & GitHub", q: "Git is…?",
    options: ["A programming language for games", "A diary/time-machine that records every change to your files", "A social media app"],
    answer: 1, explain: "Git saves snapshots of your work ('commits'). GitHub is the library where those diaries live online. You are using a repo right now!" },
  { word: "Local Storage", q: "'Saved in local storage' means…?",
    options: ["Stored on GitHub servers", "Saved in this browser, on this device only — like a notebook in your own bag", "Printed on paper automatically"],
    answer: 1, explain: "Our starter apps use local storage: close the tab, return tomorrow — your tasks & characters are still there. No account needed." }
];

const $ = function (id) { return document.getElementById(id); };

let order = [];
let current = 0;
let score = 0;
let playerName = "";
let answered = false;

function shuffle(arr) {
  const a = arr.slice();
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    const tmp = a[i]; a[i] = a[j]; a[j] = tmp;
  }
  return a;
}

function showBest() {
  const best = parseInt(localStorage.getItem(BEST_KEY) || "0", 10);
  $("bestScoreLine").textContent = best > 0 ? "🏆 Your best so far: " + best + " / " + QUESTIONS.length : "";
}

function startQuiz() {
  playerName = $("nameInput").value.trim();
  order = shuffle(QUESTIONS.map(function (_, i) { return i; }));
  current = 0; score = 0; answered = false;
  $("startScreen").hidden = true;
  $("resultScreen").hidden = true;
  $("quizScreen").hidden = false;
  showQuestion();
}

function showQuestion() {
  answered = false;
  const item = QUESTIONS[order[current]];
  $("questionCounter").textContent = "Question " + (current + 1) + " of " + QUESTIONS.length;
  $("scoreLine").textContent = "Score: " + score;
  $("quizProgress").style.width = Math.round((current / QUESTIONS.length) * 100) + "%";
  $("questionText").textContent = item.q;
  $("questionWord").textContent = "Word: " + item.word;

  const box = $("optionsBox");
  box.innerHTML = "";
  // Shuffle answer positions, but remember which is correct
  const opts = item.options.map(function (text, i) { return { text: text, correct: i === item.answer }; });
  shuffle(opts).forEach(function (opt) {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "option-btn";
    btn.textContent = opt.text;
    btn.addEventListener("click", function () { chooseAnswer(btn, opt.correct, item); });
    box.appendChild(btn);
  });

  $("feedbackBox").hidden = true;
  $("nextBtn").hidden = true;
}

function chooseAnswer(btn, isCorrect, item) {
  if (answered) return;
  answered = true;
  const buttons = document.querySelectorAll(".option-btn");
  buttons.forEach(function (b) {
    b.disabled = true;
    if (b.textContent === item.options[item.answer]) b.classList.add("correct");
  });
  const fb = $("feedbackBox");
  if (isCorrect) {
    score++;
    btn.classList.add("correct");
    fb.className = "feedback good";
    fb.textContent = "✅ Correct! " + item.explain;
  } else {
    btn.classList.add("wrong");
    fb.className = "feedback try";
    fb.textContent = "💡 Not quite — here's the picture to keep: " + item.explain;
  }
  fb.hidden = false;
  $("scoreLine").textContent = "Score: " + score;
  $("quizProgress").style.width = Math.round(((current + 1) / QUESTIONS.length) * 100) + "%";
  $("nextBtn").hidden = false;
  $("nextBtn").textContent = current === QUESTIONS.length - 1 ? "See my result 🏅" : "Next question →";
}

function showResult() {
  const best = parseInt(localStorage.getItem(BEST_KEY) || "0", 10);
  if (score > best) localStorage.setItem(BEST_KEY, String(score));

  $("quizScreen").hidden = true;
  $("resultScreen").hidden = false;

  $("certTitle").textContent = playerName ? "Well done, " + playerName + "! 🎉" : "Quiz Complete! 🎉";
  $("certScore").textContent = score + " / " + QUESTIONS.length;
  const pct = Math.round((score / QUESTIONS.length) * 100);
  let msg;
  if (pct >= 85) msg = "Outstanding! You explain tech like a teacher. Now go teach someone else — that's the leader's move. 👩🏾‍🏫";
  else if (pct >= 60) msg = "Great progress! Review the words below once, replay, and watch the score climb. Small repeats, big learning. 🌱";
  else if (pct >= 35) msg = "A strong start! Every expert was once exactly here. Read the explanations below, then play again. 💪";
  else msg = "Perfect first lap — now you know which words to revisit. Read the review below slowly, then replay. You've got this! 🚪";
  $("certMsg").textContent = msg + (score >= best && score > 0 ? " 🏆 New best score!" : "");

  const review = $("reviewList");
  review.innerHTML = "";
  QUESTIONS.forEach(function (item) {
    const div = document.createElement("div");
    div.className = "review-item";
    const w = document.createElement("p");
    w.innerHTML = "";
    const strong = document.createElement("strong");
    strong.textContent = item.word + " — ";
    w.appendChild(strong);
    w.appendChild(document.createTextNode(item.options[item.answer]));
    const ex = document.createElement("p");
    ex.textContent = "💡 " + item.explain;
    div.append(w, ex);
    review.appendChild(div);
  });
  window.scrollTo({ top: 0, behavior: "smooth" });
}

$("startBtn").addEventListener("click", startQuiz);
$("nextBtn").addEventListener("click", function () {
  current++;
  if (current >= QUESTIONS.length) showResult(); else showQuestion();
});
$("againBtn").addEventListener("click", function () {
  $("resultScreen").hidden = true;
  startQuiz();
});

showBest();
