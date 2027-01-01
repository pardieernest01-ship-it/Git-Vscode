/* Daily Focus Planner — plain JavaScript, saved in localStorage.
   Try changing the sample tasks or adding a new category! */

const STORAGE_KEY = "daily-focus-planner-v1";
const FOCUS_KEY = "daily-focus-goal-v1";
const EVENING_KEY = "daily-focus-evening-v1";

const todayLine = document.getElementById("todayLine");
const progressFill = document.getElementById("progressFill");
const progressText = document.getElementById("progressText");
const focusInput = document.getElementById("focusInput");
const taskForm = document.getElementById("taskForm");
const taskInput = document.getElementById("taskInput");
const categorySelect = document.getElementById("categorySelect");
const dateInput = document.getElementById("dateInput");
const prioritySelect = document.getElementById("prioritySelect");
const taskList = document.getElementById("taskList");
const emptyState = document.getElementById("emptyState");

let currentFilter = "all";
let tasks = loadTasks();

function todayISO() {
  const d = new Date();
  const mm = String(d.getMonth() + 1).padStart(2, "0");
  const dd = String(d.getDate()).padStart(2, "0");
  return d.getFullYear() + "-" + mm + "-" + dd;
}

function friendlyDate(iso) {
  if (!iso) return "No due date";
  const d = new Date(iso + "T12:00:00");
  return d.toLocaleDateString(undefined, { weekday: "short", month: "short", day: "numeric" });
}

function loadTasks() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) return JSON.parse(raw);
  } catch (e) { /* fresh start is fine */ }
  // First visit only: gentle starter tasks so the page doesn't feel empty.
  return [
    { id: Date.now() - 2, title: "Write today's 3 priorities", category: "Personal", date: todayISO(), priority: "Important", done: false },
    { id: Date.now() - 1, title: "Open the Code Words Quiz and play once (5 min)", category: "Code", date: todayISO(), priority: "Normal", done: false },
    { id: Date.now(), title: "Write 100 words of my novel — messy is fine!", category: "Writing", date: "", priority: "Normal", done: false }
  ];
}

function saveTasks() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks));
}

function render() {
  const today = todayISO();
  const visible = tasks.filter(function (t) {
    if (currentFilter === "today") return t.date === today;
    if (currentFilter === "important") return t.priority === "Important";
    if (currentFilter === "done") return t.done;
    return true;
  });

  // Sort: not-done first, Important first, then by date
  visible.sort(function (a, b) {
    if (a.done !== b.done) return a.done ? 1 : -1;
    if (a.priority !== b.priority) return a.priority === "Important" ? -1 : 1;
    return (a.date || "9999").localeCompare(b.date || "9999");
  });

  taskList.innerHTML = "";
  emptyState.style.display = visible.length ? "none" : "block";

  visible.forEach(function (task) {
    const li = document.createElement("li");
    li.className = "task" + (task.done ? " done" : "");

    const checkbox = document.createElement("input");
    checkbox.type = "checkbox";
    checkbox.checked = task.done;
    checkbox.setAttribute("aria-label", "Mark task done: " + task.title);
    checkbox.addEventListener("change", function () {
      task.done = checkbox.checked;
      saveTasks(); render();
    });

    const main = document.createElement("div");
    main.className = "task-main";
    const title = document.createElement("div");
    title.className = "task-title";
    title.textContent = task.title;
    const meta = document.createElement("div");
    meta.className = "task-meta";
    const cat = document.createElement("span"); cat.className = "badge"; cat.textContent = task.category;
    const due = document.createElement("span"); due.className = "badge"; due.textContent = "📅 " + friendlyDate(task.date);
    meta.append(cat, due);
    if (task.priority === "Important") {
      const imp = document.createElement("span"); imp.className = "badge important"; imp.textContent = "⭐ Important";
      meta.appendChild(imp);
    }
    if (task.priority === "Someday") {
      const som = document.createElement("span"); som.className = "badge"; som.textContent = "Someday";
      meta.appendChild(som);
    }
    main.append(title, meta);

    const del = document.createElement("button");
    del.type = "button"; del.className = "delete-btn"; del.textContent = "🗑";
    del.setAttribute("aria-label", "Delete task: " + task.title);
    del.addEventListener("click", function () {
      tasks = tasks.filter(function (t) { return t.id !== task.id; });
      saveTasks(); render();
    });

    li.append(checkbox, main, del);
    taskList.appendChild(li);
  });

  updateProgress();
}

function updateProgress() {
  const today = todayISO();
  const todays = tasks.filter(function (t) { return t.date === today; });
  if (!todays.length) {
    progressFill.style.width = "0%";
    progressText.textContent = "No tasks due today yet — add one below. 🌤️";
    return;
  }
  const doneCount = todays.filter(function (t) { return t.done; }).length;
  const pct = Math.round((doneCount / todays.length) * 100);
  progressFill.style.width = pct + "%";
  progressText.textContent = doneCount + " of " + todays.length + " done today (" + pct + "%)" +
    (pct === 100 ? " — all done! Rest now, you earned it. 🎉" : "");
}

taskForm.addEventListener("submit", function (e) {
  e.preventDefault();
  const title = taskInput.value.trim();
  if (!title) return;
  tasks.unshift({
    id: Date.now(), title: title, category: categorySelect.value,
    date: dateInput.value, priority: prioritySelect.value, done: false
  });
  taskInput.value = "";
  saveTasks(); render();
  taskInput.focus();
});

document.querySelectorAll(".filter-btn").forEach(function (btn) {
  btn.addEventListener("click", function () {
    document.querySelectorAll(".filter-btn").forEach(function (b) { b.classList.remove("active"); });
    btn.classList.add("active");
    currentFilter = btn.dataset.filter;
    render();
  });
});

document.getElementById("clearDoneBtn").addEventListener("click", function () {
  tasks = tasks.filter(function (t) { return !t.done; });
  saveTasks(); render();
});

document.getElementById("resetBtn").addEventListener("click", function () {
  if (confirm("Delete ALL tasks? This cannot be undone.")) {
    tasks = []; saveTasks(); render();
  }
});

/* One big focus */
document.getElementById("saveFocusBtn").addEventListener("click", function () {
  localStorage.setItem(FOCUS_KEY, focusInput.value.trim());
  focusInput.value = focusInput.value.trim();
  alert(focusInput.value ? "Focus saved: " + focusInput.value : "Focus cleared.");
});

/* Evening check-in */
document.getElementById("saveEveningBtn").addEventListener("click", function () {
  const note = {
    gratitude: document.getElementById("gratitudeInput").value.trim(),
    tomorrow: document.getElementById("tomorrowInput").value.trim(),
    date: todayISO()
  };
  localStorage.setItem(EVENING_KEY, JSON.stringify(note));
  document.getElementById("eveningSaved").textContent = "Saved ✓ Sleep well — tomorrow-you has a plan.";
});

/* Init */
todayLine.textContent = new Date().toLocaleDateString(undefined, {
  weekday: "long", year: "numeric", month: "long", day: "numeric"
});
dateInput.value = todayISO();
focusInput.value = localStorage.getItem(FOCUS_KEY) || "";
try {
  const eve = JSON.parse(localStorage.getItem(EVENING_KEY) || "null");
  if (eve && eve.date === todayISO()) {
    document.getElementById("gratitudeInput").value = eve.gratitude || "";
    document.getElementById("tomorrowInput").value = eve.tomorrow || "";
  }
} catch (e) { /* ignore */ }
saveTasks();
render();
