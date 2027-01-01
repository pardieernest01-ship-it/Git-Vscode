/* Ghana Help Finder — search & filter a list of community resources.
   Data lives in a JavaScript array (like a notebook of record-cards).
   Community additions save in localStorage on this device. */

const COMMUNITY_KEY = "ghana-help-finder-community-v1";

const STARTER_RESOURCES = [
  { name: "Community Clinic (CHPS-style) — first stop for care", category: "Health", area: "Your neighbourhood", who: "Everyone",
    desc: "Basic consultations, vaccinations, maternal & child health checks. Usually the cheapest first port of call.",
    ask: "Ask: What services today? What must I bring (NHIS card, records)?" },
  { name: "District Hospital", category: "Health", area: "District capital", who: "Everyone",
    desc: "Bigger services: admissions, surgery referrals, specialist clinics on set days.",
    ask: "Ask: Is my condition treated here, or do I need a referral?" },
  { name: "Public Primary & JHS", category: "Education", area: "Every community", who: "Children & Youth",
    desc: "Free basic education. Enrolment usually needs birth certificate & previous report (if transferring).",
    ask: "Ask the head teacher/P.T.A. about enrolment dates & support (feeding, uniforms)." },
  { name: "Community Library / Reading Room", category: "Education", area: "Town centres", who: "Children & Youth",
    desc: "Quiet study space, borrowed books, sometimes free classes. A safe after-school home.",
    ask: "Ask: Opening hours? Can I borrow or only read in-house?" },
  { name: "Food Bank / Church & Mosque Welfare", category: "Food & Shelter", area: "Various communities", who: "Everyone",
    desc: "Emergency food parcels & welfare support run by faith/community groups. Dignity-first: ask quietly, no shame.",
    ask: "Ask: How do I register? When are distributions?" },
  { name: "Emergency Shelter & Social Welfare Office", category: "Food & Shelter", area: "District Assembly", who: "Everyone",
    desc: "District Social Welfare helps vulnerable children, elderly & families in crisis. Start here for protection cases.",
    ask: "Ask: Who is the social welfare officer for my area?" },
  { name: "Technical & Vocational Training (TVET) / Apprenticeships", category: "Jobs & Skills", area: "District towns", who: "Children & Youth",
    desc: "Tailoring, carpentry, hairdressing, catering, electricals & more — learn a trade that earns.",
    ask: "Ask about fees, duration, tools provided & national apprenticeship programmes." },
  { name: "Youth Employment & Skills Programmes (e.g. NYA/NEIP-type initiatives)", category: "Jobs & Skills", area: "National / Regional", who: "Children & Youth",
    desc: "Government/NGO programmes rotate — check noticeboards & district assembly announcements for current intakes.",
    ask: "Ask: Is registration open now? What documents are needed?" },
  { name: "Market Women's Association / Trader Groups", category: "Jobs & Skills", area: "Main markets", who: "Traders & Farmers",
    desc: "Savings groups (susu), bulk-buying, dispute help & welfare among traders.",
    ask: "Ask association leaders about joining & savings schemes." },
  { name: "Farmer Groups & Agricultural Extension", category: "Jobs & Skills", area: "Farming communities", who: "Traders & Farmers",
    desc: "Advice on planting, inputs, farm-gate prices & where to sell. Extension officers visit communities.",
    ask: "Ask: When is the next community visit? What are today's prices?" },
  { name: "Home Visits & Elderly Support (volunteer/faith groups)", category: "Support", area: "Community-based", who: "Elderly",
    desc: "Errands, companionship, minor home help for elderly neighbours. Often organised by churches/mosques/youth groups.",
    ask: "Ask community/faith leaders who coordinates visits." },
  { name: "Disability Support & Inclusive Services", category: "Support", area: "District / National", who: "People with disabilities",
    desc: "Social welfare & disability organisations help with assessment, assistive needs & inclusion programmes.",
    ask: "Ask the District Social Welfare office how to register & be assessed." },
  { name: "Women's Groups & Skills Circles", category: "Support", area: "Communities", who: "Women",
    desc: "Savings, soap-making, baking, beadwork & business skills — income + sisterhood together.",
    ask: "Ask at community centres/churches/mosques about women's group days." }
];

function loadCommunity() {
  try { return JSON.parse(localStorage.getItem(COMMUNITY_KEY) || "[]"); }
  catch (e) { return []; }
}

let communityResources = loadCommunity();
let activeCategory = "All";
let activeWho = "All";
let searchText = "";

const grid = document.getElementById("cardsGrid");
const noResults = document.getElementById("noResults");
const resultCount = document.getElementById("resultCount");

function createEl(tag, className, text) {
  const el = document.createElement(tag);
  if (className) el.className = className;
  if (text !== undefined) el.textContent = text;
  return el;
}

function matches(resource) {
  if (activeCategory !== "All" && resource.category !== activeCategory) return false;
  if (activeWho !== "All" && resource.who !== activeWho && resource.who !== "Everyone") return false;
  if (searchText) {
    const hay = (resource.name + " " + resource.category + " " + resource.area + " " +
                 resource.who + " " + resource.desc + " " + resource.ask).toLowerCase();
    return hay.includes(searchText.toLowerCase());
  }
  return true;
}

function render() {
  const all = STARTER_RESOURCES.concat(communityResources);
  const visible = all.filter(matches);
  grid.innerHTML = "";
  visible.forEach(function (r) {
    const card = createEl("article", "help-card" + (r.community ? " community" : ""));
    const top = createEl("div", "card-top");
    top.appendChild(createEl("span", "badge-cat", r.category));
    top.appendChild(createEl("span", "badge-area", "📍 " + (r.area || "—")));
    card.appendChild(top);
    card.appendChild(createEl("h3", null, r.name));
    card.appendChild(createEl("p", null, r.desc));
    const helps = createEl("p", "helps-line", "🤲 Helps: " + r.who);
    card.appendChild(helps);
    if (r.ask) card.appendChild(createEl("p", "ask-line", "💬 " + r.ask));
    card.appendChild(createEl("p", "verified",
      r.community ? "Community-added — please verify in person." :
      "Prototype entry — confirm details in person before travelling."));
    grid.appendChild(card);
  });
  noResults.hidden = visible.length !== 0;
  resultCount.textContent = visible.length + (visible.length === 1 ? " resource found" : " resources found") +
    (activeCategory !== "All" ? " · " + activeCategory : "") +
    (activeWho !== "All" ? " · helps " + activeWho : "");
}

document.getElementById("searchInput").addEventListener("input", function (e) {
  searchText = e.target.value.trim();
  render();
});

document.querySelectorAll(".filter-btn").forEach(function (btn) {
  btn.addEventListener("click", function () {
    document.querySelectorAll(".filter-btn").forEach(function (b) { b.classList.remove("active"); });
    btn.classList.add("active");
    activeCategory = btn.dataset.category;
    render();
  });
});

document.querySelectorAll(".who-btn").forEach(function (btn) {
  btn.addEventListener("click", function () {
    document.querySelectorAll(".who-btn").forEach(function (b) { b.classList.remove("active"); });
    btn.classList.add("active");
    activeWho = btn.dataset.who;
    render();
  });
});

document.getElementById("addForm").addEventListener("submit", function (e) {
  e.preventDefault();
  communityResources.unshift({
    name: document.getElementById("newName").value.trim(),
    category: document.getElementById("newCategory").value,
    area: document.getElementById("newArea").value.trim() || "To be confirmed",
    who: document.getElementById("newWho").value,
    desc: document.getElementById("newDesc").value.trim() || "Community resource — details to be confirmed in person.",
    ask: "",
    community: true
  });
  localStorage.setItem(COMMUNITY_KEY, JSON.stringify(communityResources));
  e.target.reset();
  render();
  window.scrollTo({ top: 0, behavior: "smooth" });
  alert("Thank you! Your addition is showing at the top (saved on this device). Remember to verify details with the organisers.");
});

render();
