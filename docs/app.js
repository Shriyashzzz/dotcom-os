// dotcom.os, Inc. — interactive bits: ticker, copy buttons, theme picker.

// The same made-up headlines the terminal banner shows (banner.zsh).
const HEADLINES = [
  "Startup raises $80M to deliver socks online",
  'Analysts: "profit" is an outdated metric',
  "Y2K bug still not found; engineers keep looking",
  "Website gets one million hits, zero customers",
  "Company adds .com to its name, stock triples",
  'CEO, 22, promises to "disrupt" the mailbox',
  "Office installs its third ping-pong table",
  "IPO priced at $16 opens at $97",
  "Free pizza now the top employee benefit",
  'Experts: the internet is "probably not a fad"',
  "Banner ads now make up 47% of the web",
  "Grocery site promises delivery in 10 minutes, someday",
  'Business plan step 3 still reads "???"',
  "Engineers paid in stock options and beanbags",
  "Dial-up users report a busy signal, again",
  "Webmaster adds a visitor counter, feels powerful",
  "Portal site adds weather, horoscopes and a cat",
  "Burn rate hits a new record; team celebrates",
  "Domain name sells for more than a house",
  '"Under construction" GIF wins design award',
  "Investor funds an idea written on a napkin",
  'Survey: 9 in 10 startups plan to "go viral"',
  "Free email accounts now outnumber people",
  'Analyst raises price target to "the moon"',
  "Startup hires a Chief Synergy Officer",
  "Startup pivots from socks to socks-as-a-service",
  "Company's only product is its stock",
  "Intern accidentally promoted to VP of Synergy",
  "Site sells nothing, valued at everything",
  "Analysts rename $0 revenue \"pre-profit\"",
  "Office swaps chairs for exercise balls; output unchanged",
  "Startup throws $2M party to celebrate first customer",
  "Company mascot now earns more than its engineers",
  "Webmaster demands \"Webmaster\" on business card, gets it",
  "Banner ad clicked for the first time; company goes public",
  "Free shipping on 400-lb couches; CFO \"confident\"",
  "Company registers a domain for every word in the dictionary",
  "Stock jumps 300% after CEO says \"internet\" on TV",
  "Eyeballs now accepted as currency in Silicon Valley",
  "Startup hires 400 people before deciding what it does",
  "Burn rate exceeds speed of light; physicists baffled",
  "Engineer finds the Y2K bug; it was a sticky note",
  "Venture capitalists fund each other in an infinite loop",
  "Company renames itself e-Company, triples overnight",
  "Pizza budget now larger than research budget",
  "Survey: 0 out of 1 customers satisfied",
  "Startup goes public, goes private, goes home",
  "Dial-up user finishes downloading 1999 movie trailer",
  "Investors mistake \"vaporware\" for hardware, invest anyway",
  "Office ping-pong league declares itself profitable",
  "CTO's only job is updating the \"under construction\" GIF",
  "Mouse pad startup now worth more than the mouse",
  "Mission statement now longer than the runway",
  "Visitor counter rolls over to zero; servers panic",
  "Firm promises to \"monetize later\"; later never arrives",
  "Someone actually read the terms of service",
  "Company's entire server is a laptop under a desk",
  "Analysts: it's not a bubble, it's a \"very round market\"",
  "Fax machine startup insists it is \"the future\"",
  "Online pet store accepts a goldfish as payment",
  "Startup offers stock options instead of a salary, and a parking spot",
  "Company adds a portal, a search box and a horoscope, calls it a strategy",
  "New browser plugin required to view the browser plugin",
  "Tech CEO wears a turtleneck; stock up 12%",
  "Startup's logo is a swoosh, a planet and the letter e",
  "Customer support line answered by a fax machine",
  "Server room is just a closet with a fan pointed at it",
  "Company celebrates one millionth page view, all by the founder",
  "Website now 80% intro animation, 20% \"skip intro\" button",
  "CEO promises \"clicks and mortar\"; nobody knows what it means",
  "Business card lists job title as \"Chief Evangelist of Tomorrow\"",
  "Startup's revenue forecast drawn by hand, upside down",
  "Modem screams for 45 seconds, connects at 28.8k",
  "Email inbox fills up at 10 MB; user deletes the internet",
  "Venture capitalist asks \"but does it have a dot-com in it?\"",
];

// The built-in themes, straight from lib/themes.zsh:
// bg fg text dim user dir branch spark arrow error
const THEMES = {
  "soft-silver": ["#101624", "#a9b3c6", "#e7ecf5", "#6b7792", "#c5b8ef", "#8fb3ff", "#9fd3a8", "#e8b4d8", "#8fb3ff", "#f08a8a", "quiet pastels on late-night navy"],
  "aqua-night": ["#0b1630", "#b9c2cf", "#eef3fb", "#5d6c88", "#3fa9ff", "#ff9a2e", "#a6e22e", "#ff6ac1", "#3fa9ff", "#ff5f57", "bright aqua, tangerine and lime"],
  "ice": ["#0c1822", "#b8cad6", "#f0f7ff", "#557080", "#7fe7ff", "#e6f1ff", "#9be38a", "#c9a7ff", "#7fe7ff", "#ff6b81", "icy cyan and lavender"],
  "sunset": ["#1a1030", "#cfc6e6", "#ffffff", "#7d72a0", "#ff7bd5", "#ffb86b", "#7fe7ff", "#ffe66d", "#ff7bd5", "#ff5f87", "Y2K pink, peach and cyan"],
  "bondi": ["#eef6f8", "#2e4a55", "#10262e", "#8aa3ab", "#00788a", "#c45f0c", "#3b7f14", "#8a4fd0", "#0095a8", "#c8322a", "light: frosty white and teal"],
  "geocities": ["#000000", "#c0c0c0", "#ffffff", "#808080", "#ff00ff", "#00ffff", "#00ff00", "#ffff00", "#ff00ff", "#ff3333", "your 1997 homepage, rainbow name"],
  "irc": ["#000000", "#c0c0c0", "#ffffff", "#6a6a6a", "#55ffff", "#ffff55", "#55ff55", "#ff55ff", "#c0c0c0", "#ff5555", "the prompt is a chat line"],
  "dos": ["#c0c0c0", "#000000", "#000080", "#5a5a5a", "#000080", "#000000", "#800000", "#006e6e", "#000000", "#a00000", "a beige office PC, C:\\>"],
  "ticker": ["#000000", "#c8c8c8", "#ffffff", "#6a6a6a", "#ffb000", "#4fc3ff", "#3ddc84", "#ffb000", "#ffb000", "#ff4040", "you are a stock"],
  "matrix": ["#020a02", "#8fd18f", "#d8ffd8", "#3d7a3d", "#b6ff9e", "#5cff5c", "#2fd12f", "#b6ff9e", "#5cff5c", "#ff6b6b", "wake up, you…"],
  "pager": ["#9aa77c", "#1d2614", "#0c1208", "#4f5b37", "#0c1208", "#1d2614", "#26331a", "#0c1208", "#0c1208", "#4a1010", "a 1997 beeper LCD"],
  "win98": ["#008080", "#ffffff", "#ffffff", "#ffffff", "#ffff7f", "#ffffff", "#ffffff", "#ffff7f", "#ffff7f", "#ffff7f", "layout=win98|arrow=►|tidy=►|bar=#000080|face=#c0c0c0|alert=#c00000|barfg=#9fe8ff|bardim=#c9d3f0|err=dotcom-os has performed an illegal operation: {code} {text}|typo=Cannot find \"{cmd}\". Check the name and try again. (404)"],
  "winamp": ["#0b0b10", "#b9c2b9", "#ffffff", "#7fb87f", "#3cff3c", "#3cff3c", "#7fd6ff", "#d6ff3c", "#3cff3c", "#ff9f3c", "layout=winamp|arrow=▸▸|tidy=▸▸|lcd=#142014|lcd2=#0f170f|unlit=#3f6f3f|err={code} {text}|typo=track not found: {cmd} (404)"],
  "receipt": ["#f4efe3", "#2b2b2b", "#2b2b2b", "#6f6857", "#2b2b2b", "#2b2b2b", "#2b2b2b", "#8a5a00", "#2b2b2b", "#b3261e", "layout=receipt|arrow=$|tidy=$|leader=#9a927f|err={code} {text}|typo=item not found: {cmd} (404)"],
  "arcade": ["#07060f", "#c9c6e0", "#ffffff", "#9f9ab8", "#ffffff", "#ffffff", "#00e5ff", "#ff8fe0", "#ffd400", "#ff4d4d", "layout=arcade|arrow=▶|tidy=▶|lost=#8a85a8|err={code} {text}|timer=TIME {t}|typo=unknown move: {cmd} (404)"],
  "blueprint": ["#0f3b6e", "#d6e6f7", "#ffffff", "#8fb8e3", "#ffffff", "#ffffff", "#ffe08a", "#ffe08a", "#ffffff", "#ffc2b3", "layout=blueprint|arrow=└▶|tidy=└▶|err={code} {text}|typo=part not found: {cmd} (404)"],
  "metro": ["#121417", "#c3c8d0", "#ffffff", "#8b939f", "#ffffff", "#ffffff", "#2fbf71", "#f2b84b", "#2fbf71", "#ff6b6b", "layout=metro|arrow=→|tidy=→|lines=#ff9f1c #3fa9ff #e84fa0 #f2c230 #9b6bff|err={code} {text}|timer=⏲ {t} between stations|typo=no such station: {cmd} (404)"],
  "heist": ["#0d0d0d", "#e9e9e9", "#ffffff", "#b8b8b8", "#ffffff", "#ffffff", "#ffffff", "#ff4d56", "#ff4d56", "#ff4d56", "layout=heist|arrow=◣|tidy=◣|chip=#c8101b|scrap=#3a3a3a|err={code} {text}|timer=⌁ in and out in {t}|typo=no such target: {cmd} (404)"],
  "spreadsheet": ["#ffffff", "#1f1f1f", "#1f1f1f", "#5f6368", "#1f1f1f", "#1f1f1f", "#1f1f1f", "#b06000", "#1e7145", "#b3261e", "layout=spreadsheet|arrow=fx =|tidy=fx =|head=#f1f3f4|grid=#80868b|sel=#d9efe2|bad=#fce8e6|err={code} {text}|timer==DURATION() → {t}|typo=#NAME? {cmd} (404)"],
  "vitals": ["#050807", "#b5c7bd", "#ffffff", "#7f968a", "#ffffff", "#ffffff", "#6ad7ff", "#ffc857", "#4fe3d8", "#ff5a5a", "layout=vitals|arrow=♥|tidy=♥|meters=#ffc857|err={code} {text}|timer=⌁ {t}|typo=no pulse: {cmd} (404)"],
  "mission": ["#0a1020", "#c8d0e0", "#ffffff", "#8a96b0", "#ffffff", "#ffb000", "#7fd0ff", "#ffb000", "#ffb000", "#ff8a80", "layout=mission|arrow=▸|tidy=▸|abort=#d93a2f|rule=#56658a|err=exit {code} · {text}|timer=T+{t} · NOMINAL|typo=unknown procedure: {cmd} (404)"],
  "script": ["#1c1b19", "#e8e4da", "#ffffff", "#a39d90", "#c9b27c", "#ffffff", "#ffffff", "#ffffff", "#c9b27c", "#ff9a8c", "layout=script|arrow=YOU:|tidy=YOU:|err=The command fails: {code} {text}. Silence.|timer=                    ({t} LATER)|typo=Nobody here knows \"{cmd}\". (404)"],
  "weather": ["#0e1a2b", "#cdd8e6", "#ffffff", "#8fa3bb", "#ffffff", "#ffffff", "#cdd8e6", "#ffcc4d", "#7fc4ff", "#ffcc4d", "layout=weather|arrow=›|tidy=›|err={code} {text}|timer=☁ that took {t}|typo=no forecast for {cmd} (404)"],
  "pill": ["#17171c", "#c9c9d4", "#e4e4ec", "#8b8b99", "#c4b5fd", "#a78bfa", "#86efac", "#fcd34d", "#a78bfa", "#fca5a5", "layout=pill|arrow=❯|tidy=❯|chip=#2a2a35|gitchip=#1f2e26|badgechip=#1d2638|badgefg=#93c5fd|errchip=#3a1f22|err={code} {text}|typo=✕ {cmd}: not found (404)"],
  "swiss": ["#f5f5f0", "#111111", "#111111", "#5f5f5a", "#111111", "#111111", "#111111", "#111111", "#111111", "#c8001a", "layout=swiss|arrow=→|tidy=→|err={code} {text}|timer=TIME {t}|typo=EXIT 404  {cmd}: not found"],
  "http": ["#0f1117", "#c4c9d4", "#ffffff", "#858d9c", "#ffffff", "#ffffff", "#9ece6a", "#e0af68", "#7aa2f7", "#ff6b6b", "layout=http|arrow=> GET|tidy=> GET|ok=#9ece6a|err={code} {text}|timer=< X-Response-Time: {t}|typo=< HTTP/1.1 404 Not Found: {cmd}"],
  "dialup": ["#11131a", "#c3c8d4", "#ffffff", "#8a93a6", "#ffffff", "#ffffff", "#7fd1ff", "#7fd1ff", "#7fd1ff", "#ff6b6b", "layout=dialup|arrow=ATDT|tidy=ATDT|lit=#ffb000|unlit=#868ea2|err={code} {text}|timer=handshake took {t}|typo=NO DIALTONE: {cmd} (404)"],
};

// the ones with their own words: most change the layout too (geocities and
// matrix keep it and change the symbols); the rest only change colors
const PERSONALITY = [
  "geocities", "irc", "dos", "ticker", "matrix", "pager",
  "win98", "winamp", "receipt", "arcade", "blueprint", "metro", "heist", "spreadsheet",
  "vitals", "mission", "script", "weather", "pill", "swiss", "http", "dialup",
];

const $ = (sel, root = document) => root.querySelector(sel);
const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

// the page knows scripts run: copy buttons and the like show up (see styles.css)
document.documentElement.classList.add("js");

// saved settings; a browser that blocks storage just forgets them
const store = {
  get(key) {
    try { return localStorage.getItem(key); } catch { return null; }
  },
  set(key, value) {
    try { localStorage.setItem(key, value); } catch { /* storage blocked */ }
  },
};

/* ── announcement bar ─────────────────────────────────────────────── */

const announce = $("#announce");
if (announce) {
  if (store.get("dotcom-announce") === "closed") announce.hidden = true;
  $(".announce-close", announce).addEventListener("click", () => {
    announce.hidden = true;
    store.set("dotcom-announce", "closed");
  });
}

/* ── ticker ───────────────────────────────────────────────────────── */

const track = $("#ticker-track");
if (track) {
  const shuffled = [...HEADLINES].sort(() => Math.random() - 0.5).slice(0, 10);
  const fixed = [...track.children].map((el) => el.outerHTML);
  const news = shuffled.map((h) => {
    const span = document.createElement("span");
    span.className = "tick news";
    span.textContent = h;
    return span.outerHTML;
  });
  // interleave market data with headlines, then run it twice for a seamless loop
  const items = [];
  news.forEach((n, i) => { items.push(fixed[i % fixed.length], n); });
  const run = `<div class="ticker-run">${items.join("")}</div>`;
  const copy = `<div class="ticker-run" aria-hidden="true">${items.join("")}</div>`;
  track.innerHTML = `<div class="ticker-belt">${run}${copy}</div>`;
  // with reduced motion it stands still and scrolls by hand (see scroll stops below)
  track.dataset.scrollLabel = "Market ticker, scrolls sideways";

  const toggle = $("#ticker-toggle");
  // the label says what a click does: Pause, then Play
  toggle.addEventListener("click", () => {
    const paused = track.parentElement.classList.toggle("paused");
    toggle.textContent = paused ? "Play" : "Pause";
  });
}

/* ── press list ───────────────────────────────────────────────────── */

const press = $("#press-list");
if (press) {
  const picks = [...HEADLINES].sort(() => Math.random() - 0.5).slice(0, 5);
  const wires = ["Dot-Com Daily", "The Bubble Gazette", "Valuation Weekly", "Burn Rate Report", "The Synergy Times"];
  press.replaceChildren(); // the page ships five fixed headlines for no-script visitors
  picks.forEach((h, i) => {
    const li = document.createElement("li");
    li.textContent = h;
    const small = document.createElement("small");
    small.textContent = wires[i];
    li.append(small);
    press.append(li);
  });
}

/* ── copy buttons: used things get stamped ────────────────────────── */

const status = $("#copy-status");

// a chip shows the command and is named for what it does; it wraps only
// between words, never inside "--marketplace" or "soft-silver"
function chipText(btn, text) {
  btn.replaceChildren();
  text.split(" ").forEach((word, i) => {
    if (i) btn.append(" ");
    const w = document.createElement("span");
    w.textContent = word;
    btn.append(w);
  });
  btn.setAttribute("aria-label", `Copy: ${text}`);
}

// commands to try ship as plain code; with a script running they become buttons
document.querySelectorAll("code.chip").forEach((code) => {
  const btn = document.createElement("button");
  btn.type = "button";
  btn.className = code.className;
  if (code.id) btn.id = code.id;
  btn.dataset.copyText = code.dataset.copyText || code.textContent;
  chipText(btn, code.textContent);
  code.replaceWith(btn);
});

async function copyText(text) {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    const area = document.createElement("textarea");
    area.value = text;
    area.style.position = "fixed";
    area.style.opacity = "0";
    document.body.append(area);
    area.select();
    const ok = document.execCommand("copy");
    area.remove();
    return ok;
  }
}

document.addEventListener("click", async (event) => {
  const btn = event.target.closest(".copy");
  if (!btn) return;
  const source = btn.dataset.copy ? $(btn.dataset.copy) : null;
  const text = btn.dataset.copyText || (source ? source.textContent.trim() : "");
  if (!text) return;

  const ok = await copyText(text);
  if (status) status.textContent = ok ? `Copied: ${text}` : "Couldn't copy. Select the text and copy it yourself.";
  if (!ok) return;

  btn.removeAttribute("data-stamped");
  void btn.offsetWidth; // restart the stamp animation
  btn.setAttribute("data-stamped", "");
  clearTimeout(btn._stampTimer);
  btn._stampTimer = setTimeout(() => btn.removeAttribute("data-stamped"), 1800);
});

/* ── scroll stops: a box that scrolls sideways gets a tab stop ─────── */

// only while it really scrolls (wide screenshots on phones, the ticker with
// reduced motion); on a desktop the same box is not an empty tab stop
const scrollers = [...document.querySelectorAll("[data-scroll-label]")];
function scrollStops() {
  scrollers.forEach((el) => {
    const scrolls = /auto|scroll/.test(getComputedStyle(el).overflowX) && el.scrollWidth > el.clientWidth + 1;
    if (scrolls) {
      el.tabIndex = 0;
      el.setAttribute("role", "region");
      el.setAttribute("aria-label", el.dataset.scrollLabel);
    } else if (el.hasAttribute("tabindex")) {
      if (document.activeElement === el) el.blur();
      el.removeAttribute("tabindex");
      el.removeAttribute("role");
      el.removeAttribute("aria-label");
    }
  });
}
if (scrollers.length) {
  scrollStops();
  window.addEventListener("load", scrollStops); // images are in, sizes are final
  if ("ResizeObserver" in window) new ResizeObserver(scrollStops).observe(document.documentElement);
  else window.addEventListener("resize", scrollStops);
  reduceMotion.addEventListener("change", scrollStops);
}

/* ── the crash chart: on phones it opens on the crash itself ──────── */

function showTheCrash() {
  document.querySelectorAll(".window-scroll[data-scroll-end]").forEach((w) => {
    w.scrollLeft = w.scrollWidth;
  });
}
window.addEventListener("load", showTheCrash);
window.matchMedia("(max-width: 760px)").addEventListener("change", showTheCrash);

/* ── the demo recording: Pause shows its last frame, Play runs it again ── */

const demo = $("#demo");
const demoToggle = $("#demo-toggle");
if (demo && demoToggle) {
  const img = $("img", demo);
  const altPlaying = img.alt;
  // the script decides from here on: drop the reduced-motion stills, keep one source per size
  demo.querySelectorAll(".demo-reduced").forEach((s) => s.remove());
  const frames = [...demo.querySelectorAll("source[data-still]"), img].map((el) => ({
    el,
    attr: el.tagName === "IMG" ? "src" : "srcset",
    gif: el.getAttribute(el.tagName === "IMG" ? "src" : "srcset"),
    still: el.dataset.still,
  }));
  let chosen = false; // once someone presses the button, a settings change won't override it
  const setDemo = (playing) => {
    frames.forEach((f) => f.el.setAttribute(f.attr, playing ? f.gif : f.still));
    img.alt = playing ? altPlaying : img.dataset.altStill;
    // the label says what a click does, like the ticker's
    $(".demo-glyph", demoToggle).textContent = playing ? "❚❚" : "▶";
    $(".demo-word", demoToggle).textContent = playing ? "Pause" : "Play";
    demoToggle.dataset.playing = String(playing);
  };
  setDemo(!reduceMotion.matches);
  reduceMotion.addEventListener("change", () => { if (!chosen) setDemo(!reduceMotion.matches); });
  demoToggle.addEventListener("click", () => {
    chosen = true;
    setDemo(demoToggle.dataset.playing !== "true");
  });
}

/* ── theme picker: the prompt, drawn in each theme's real colors ──── */

const picker = $("#theme-picker");
const term = $("#theme-term");
const win = $("#theme-window");
const title = $("#theme-title");
const cmd = $("#theme-cmd");

function luminance(hex) {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const c = parseInt(hex.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}
function contrast(a, b) {
  const [x, y] = [luminance(a), luminance(b)].sort((m, n) => n - m);
  return (x + 0.05) / (y + 0.05);
}
function mix(a, b, t) {
  const ch = (h, i) => parseInt(h.slice(i, i + 2), 16);
  return "#" + [1, 3, 5].map((i) => Math.round(ch(a, i) + (ch(b, i) - ch(a, i)) * t).toString(16).padStart(2, "0")).join("");
}
// the theme's own color, nudged toward its text color only as far as it
// takes to be readable on the page
function readable(color, bg, toward) {
  let out = color;
  for (let t = 0.1; contrast(out, bg) < 4.5 && t <= 1; t += 0.1) out = mix(color, toward, t);
  return out;
}

function span(color, text, bold = false, background = "") {
  const s = document.createElement("span");
  s.style.color = color;
  if (background) s.style.backgroundColor = background;
  if (bold) s.className = "b";
  s.textContent = text;
  return s;
}

function renderTheme(name) {
  const [bg, ...raw] = THEMES[name];
  const lift = (c) => readable(c, bg, raw[1]);
  const [fg, text, dim, user, dir, branch, spark, arrow, error] = raw.slice(0, 9).map(lift);
  win.style.backgroundColor = bg;
  term.style.color = fg;
  title.textContent = `${name} — zsh`;
  if (cmd.tagName === "BUTTON") chipText(cmd, `dotcom theme ${name}`);
  else cmd.textContent = `dotcom theme ${name}`;
  cmd.dataset.copyText = `dotcom theme ${name}`;

  // each personality theme has its own words (and most their own layout), as in the terminal
  const rainbow = (word) => word.split("").map((ch, i) => span([user, dir, branch, spark, error, arrow][i % 6], ch, true));
  const looks = {
    geocities: {
      typo: [span(error, "✖ "), span(fg, "gti", true), span(error, ".html is UNDER CONSTRUCTION (404)")],
      timer: [span(dim, "☆ page loaded in "), span(text, "42.0s"), span(dim, "! please sign my guestbook ☆")],
      prompt: [span(error, "~"), span(dir, "*"), span(branch, "~"), span(fg, " "), ...rainbow("shriyash"), span(dim, " ~ "), span(dir, "~/startup"), span(dim, " ~ "), span(branch, "⎇ main"), span(spark, " ☆")],
      arrow: "☞ ",
    },
    irc: {
      typo: [span(error, "-!- gti: No such nick/channel (404)")],
      timer: [span(dim, "-!- netsplit over, that took "), span(text, "42.0s")],
      prompt: [span(dim, "[14:05] <"), span(user, "shriyash", true), span(dim, "@"), span(dir, "startup"), span(dim, "("), span(branch, "main ✱ ↑2"), span(dim, ")>")],
      arrow: "",
    },
    dos: {
      typo: [span(error, "Bad command or file name: gti")],
      timer: [span(dim, "42.0s elapsed.        1 file(s) copied.")],
      prompt: [span(text, "C:\\USERS\\SHRIYASH\\STARTUP"), span(branch, " [MAIN]"), span(text, ">")],
      arrow: "",
    },
    ticker: {
      typo: [span(error, "▼ UNKNOWN SYMBOL: gti")],
      timer: [span(dim, "trade settled in "), span(text, "42.0s"), span(dim, " (T+0)")],
      prompt: [span(user, "$SHRI", true), span(text, " 104.20 "), span(branch, "▲ +4.20%"), span(dim, " │ "), span(dir, "~/startup"), span(dim, " │ "), span(branch, "main ✱ ↑2")],
      arrow: "» ",
    },
    matrix: {
      typo: [span(error, "there is no "), span(fg, "gti", true), span(error, ".")],
      timer: [span(dim, "that took "), span(text, "42.0s"), span(dim, ". it was always going to.")],
      prompt: [span(branch, "wake up, "), span(user, "shriyash", true), span(branch, "…"), span(dim, " ▸ "), span(dir, "~/startup"), span(dim, " ▸ "), span(branch, "⎇ main")],
      arrow: "▸ ",
    },
    // the themes with a shape of their own (lib/layouts.zsh); a few colors
    // that are not one of the ten (a title bar, a chip) come from the theme
    win98: {
      typo: [span(error, 'Cannot find "gti". Check the name and try again. (404)')],
      timer: [span("#000000", " ⌛ Copying files… done.  ", false, "#c0c0c0"), span("#000000", "42.0s ", true, "#c0c0c0")],
      prompt: [
        span("#ffffff", " ▣ ", false, "#000080"), span("#ffffff", "startup", true, "#000080"), span("#ffffff", " — ", false, "#000080"),
        span("#9fe8ff", "main ✱ ↑2", false, "#000080"), span("#c9d3f0", "  node 22.11     2:05PM ", false, "#000080"),
        span("#000000", " _ ", false, "#c0c0c0"), span("#000000", " ", false, "#000080"), span("#000000", " □ ", false, "#c0c0c0"),
        span("#000000", " ", false, "#000080"), span("#000000", " × ", false, "#c0c0c0"),
      ],
      arrow: "► ",
    },
    winamp: {
      typo: [span(error, "track not found: gti (404)")],
      timer: [span(user, "♪ 42.0s "), span(user, "▮▮▮▮"), span("#3f6f3f", "▮▮▮▮")],
      prompt: [
        span(user, " ▶ PLAYING  ", true, "#142014"), span(dir, "1. startup", true, "#142014"), span(branch, "  ♫ main ✱ ↑2          ", false, "#142014"), span(fg, "\n"),
        span(dim, "  ◀◀  ▶  ❚❚  ■  ▶▶     node 22.11      2:05pm ", false, "#0f170f"),
      ],
      arrow: "▸▸ ",
    },
    receipt: {
      typo: [span(error, "item not found: gti (404)")],
      timer: [span(dim, "  subtotal"), span("#9a927f", " ............................ "), span(text, "42.0s", true)],
      prompt: [span(dim, "#0003  "), span(dir, "startup", true), span("#9a927f", " ....... "), span(branch, "main ✱ ↑2"), span("#9a927f", " ....... "), span(dim, "node 22.11 · 2:05PM")],
      arrow: "$ ",
    },
    arcade: {
      typo: [span(error, "unknown move: gti (404)")],
      timer: [span(dim, "TIME "), span(text, "42.0s")],
      prompt: [span(error, "1UP", true), span(text, " 000300   "), span(error, "♥♥♥   "), span(branch, "STAGE "), span(dir, "startup", true), span(branch, "   ⚑ main ✱ ↑2"), span(dim, "   node 22.11")],
      arrow: "▶ ",
    },
    blueprint: {
      typo: [span(error, "part not found: gti (404)")],
      timer: [span(dim, "├────────────────── "), span(text, "42.0s"), span(dim, " ──────────────────┤")],
      prompt: [span(dim, "┌─ "), span(dir, "startup", true), span(dim, " ─ "), span(branch, "main ✱ ↑2"), span(dim, " ─ "), span(fg, "node 22.11"), span(dim, " ─── DWG 0003 · 2:05pm ─┐")],
      arrow: "└▶ ",
    },
    metro: {
      typo: [span(error, "no such station: gti (404)")],
      timer: [span(dim, "⏲ 42.0s between stations")],
      prompt: [
        span(THEMES.metro[0], " M ", true, THEMES.metro[6]), span(branch, " main line", true), span(spark, "  ✱ minor delays"), span(dim, "  ↑2 waiting to depart"), span(fg, "\n"),
        span(dim, "○"), span(fg, " ~ "), span(branch, "━━ ● "), span(fg, "code "), span(branch, "━━ "), span(text, "◉ startup", true),
      ],
      arrow: "→ ",
    },
    heist: {
      typo: [span(error, "no such target: gti (404)")],
      timer: [span(dim, "⌁ in and out in "), span(text, "42.0s")],
      prompt: [
        span(error, "◣"), span("#ffffff", " TARGET ", true, "#c8101b"), span(fg, " "),
        ..."startup".split("").map((ch, i) => span(["#0d0d0d", "#ffffff", "#ffffff"][i % 3], ch, true, ["#ffffff", "#c8101b", "#3a3a3a"][i % 3])),
        span(dim, " in code"), span(text, "   ✂ main ✱ ↑2", true), span(dim, "   node 22.11"),
      ],
      arrow: "◣ ",
    },
    spreadsheet: {
      typo: [span(error, "#NAME? gti (404)")],
      timer: [span(dim, "=DURATION() → "), span(text, "42.0s")],
      prompt: [
        span(dim, "   ", false, "#f1f3f4"), span("#80868b", "│"), span(dim, " A       ", false, "#f1f3f4"), span("#80868b", "│"),
        span(dim, " B         ", false, "#f1f3f4"), span("#80868b", "│"), span(dim, " C          ", false, "#f1f3f4"), span("#80868b", "│"), span(fg, "\n"),
        span(dim, " 3 ", false, "#f1f3f4"), span("#80868b", "│"), span(dir, " startup ", true, "#d9efe2"), span("#80868b", "│"),
        span(fg, " main ✱ ↑2 "), span("#80868b", "│"), span(fg, " node 22.11 "), span("#80868b", "│"),
      ],
      arrow: "fx = ",
    },
    vitals: {
      typo: [span(error, "no pulse: gti (404)")],
      timer: [span(dim, "⌁ "), span(text, "42.0s")],
      prompt: [
        span(arrow, "♥", true), span(arrow, " ╌╱╲╌╱╲╌╱╲╌  "), span(dir, "startup", true), span(dim, " in code"), span(branch, "  main ✱ ↑2"), span(dim, "  node 22.11"), span(fg, "\n"),
        span("#ffc857", "CPU 18%  MEM 61%  BAT 82%⚡"),
      ],
      arrow: "♥ ",
    },
    mission: {
      typo: [span(error, "unknown procedure: gti (404)")],
      timer: [span(dim, "T+"), span(text, "42.0s"), span(dim, " · NOMINAL")],
      prompt: [span(dim, "MISSION "), span(text, "startup", true), span("#56658a", " │ "), span(dim, "STAGE "), span(dir, "base", true), span("#56658a", " │ "), span(dim, "VEHICLE "), span(branch, "main ✱ ↑2"), span("#56658a", " │ "), span(fg, "node 22.11")],
      arrow: "▸ ",
    },
    script: {
      typo: [span(error, 'Nobody here knows "gti". (404)')],
      timer: [span(dim, "                    (42.0s LATER)")],
      prompt: [span(text, "INT. ~/STARTUP — MAIN ✱ ↑2 — DAY", true), span(dim, "     node 22.11 · 2:05pm")],
      arrow: "YOU: ",
    },
    weather: {
      typo: [span(error, "no forecast for gti (404)")],
      timer: [span(dim, "☁ that took "), span(text, "42.0s")],
      prompt: [span(fg, "☁ "), span(dir, "startup", true), span(dim, " in code"), span(branch, "   main ✱"), span(dim, " cloudy"), span(arrow, "   ↑2 front moving out"), span(dim, "   2:05pm")],
      arrow: "› ",
    },
    pill: {
      typo: [span(error, "✕ gti: not found (404)")],
      timer: [span(text, " ⏱ 42.0s ", false, "#2a2a35")],
      prompt: [
        span(THEMES.pill[0], " startup ", true, THEMES.pill[6]), span(fg, " "), span(fg, " code ", false, "#2a2a35"), span(fg, " "),
        span(branch, " main ✱ ↑2 ", false, "#1f2e26"), span(fg, " "), span("#93c5fd", " node 22.11 ", false, "#1d2638"), span(dim, "      2:05pm"),
      ],
      arrow: "❯ ",
    },
    swiss: {
      typo: [span(error, "EXIT 404  gti: not found")],
      timer: [span(dim, "TIME "), span(text, "42.0s")],
      prompt: [
        span(fg, "━".repeat(56)), span(fg, "\n"),
        span(dim, "DIR "), span(dir, "startup", true), span(dim, "   GIT "), span(branch, "main ✱ ↑2"), span(dim, "   RUN "), span(fg, "node 22.11"), span(dim, "     14:05"),
      ],
      arrow: "→ ",
    },
    http: {
      typo: [span(error, "< HTTP/1.1 404 Not Found: gti")],
      timer: [span(dim, "< X-Response-Time: "), span(text, "42.0s")],
      prompt: [
        span(dim, "< HTTP/1.1 "), span(THEMES.http[6], "200 OK"), span(dim, "                    Date: 2:05pm"), span(fg, "\n"),
        span(dim, "< Location: "), span(dir, "startup", true), span(dim, "  < Branch: "), span(branch, "main ✱ ↑2"), span(dim, "  < X-Runtime: "), span(fg, "node 22.11"),
      ],
      arrow: "> GET ",
    },
    dialup: {
      typo: [span(error, "NO DIALTONE: gti (404)")],
      timer: [span(dim, "handshake took "), span(text, "42.0s")],
      prompt: [
        span("#ffb000", "● SD", true), span(fg, "  "), span("#868ea2", "○ RD"), span(fg, "  "), span("#ffb000", "● CD", true), span(fg, "   "),
        span(dir, "startup", true), span(dim, " in code"), span(branch, "   main ✱ ↑2"), span(dim, "   node 22.11"),
      ],
      arrow: "ATDT ",
    },
    pager: {
      typo: [span(error, "PAGE FAILED: gti NOT FOUND")],
      timer: [span(dim, "MSG RCVD AFTER "), span(text, "42.0s")],
      prompt: [span(dim, "▣ "), span(text, "2:05P "), span(user, "SHRIYASH", true), span(dir, " ~/STARTUP"), span(branch, " [MAIN]")],
      arrow: "> ",
    },
  };
  const look = looks[name] || {
    typo: [span(error, "✖ 404", true), span(fg, " page "), span(fg, "gti", true), span(fg, " not found")],
    timer: [span(dim, "⏱ downloaded in "), span(text, "42.0s"), span(dim, " @ 56k")],
    prompt: [
      span(error, "●"), span(dir, "●"), span(branch, "●"), span(fg, " "),
      span(dir, "startup", true),
      span(fg, "  "), span(branch, "⎇ main"), span(spark, " ✱"), span(branch, " ↑2"),
      span(fg, "  "), span(dim, "node 22.11"),
    ],
    arrow: "➜ ",
  };
  const typed = (command) => (look.arrow ? [span(arrow, look.arrow, true), span(fg, command)] : [...look.prompt, span(fg, " " + command)]);

  const lines = [
    typed("gti status"),
    look.typo,
    [span(dim, "  did you mean "), span(user, "git status", true), span(dim, " ?")],
    [],
    typed("sleep 42"),
    look.timer,
    [],
    ...(look.arrow ? [look.prompt, typed("dotcom theme " + name)] : [typed("dotcom theme " + name)]),
  ];

  term.replaceChildren();
  lines.forEach((parts, i) => {
    parts.forEach((p) => term.append(p));
    if (i < lines.length - 1) term.append("\n");
  });

  // one tab stop for the whole picker: the checked theme
  picker.querySelectorAll(".theme-option").forEach((opt) => {
    const on = opt.dataset.theme === name;
    opt.setAttribute("aria-checked", String(on));
    opt.tabIndex = on ? 0 : -1;
  });
  const status = $("#theme-status");
  if (status) status.textContent = `Previewing ${name}: ${THEMES[name][10]}`;
  store.set("dotcom-theme", name);
}

if (picker) {
  // one choice, so one radio group of every theme; the two category headings
  // are drawn for the eye, and each radio carries its category as a description
  picker.setAttribute("role", "radiogroup");
  picker.setAttribute("aria-label", "Themes");
  const groups = [
    ["With a personality", "Their own words; most change the layout too.", PERSONALITY],
    ["Color schemes", "The classic layout in new colors.", Object.keys(THEMES).filter((n) => !PERSONALITY.includes(n))],
  ];
  groups.forEach(([heading, note, names], gi) => {
    const group = document.createElement("div");
    group.className = "theme-group";
    group.setAttribute("role", "none");
    const h = document.createElement("p");
    h.className = "theme-group-title";
    h.id = `theme-group-${gi}`;
    h.setAttribute("aria-hidden", "true");
    h.append(heading);
    const n = document.createElement("span");
    n.textContent = note;
    h.append(n);
    const radios = document.createElement("div");
    radios.className = "theme-radios";
    radios.setAttribute("role", "none");
    group.append(h, radios);
    picker.append(group);
    names.forEach((name) => addOption(radios, name, THEMES[name], h.id));
  });

  function addOption(group, name, t, describedBy) {
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "theme-option";
    btn.setAttribute("role", "radio");
    btn.setAttribute("aria-describedby", describedBy);
    btn.dataset.theme = name;

    const sw = document.createElement("span");
    sw.className = "swatch";
    sw.setAttribute("aria-hidden", "true");
    [t[0], t[4], t[5], t[6], t[7]].forEach((c) => {
      const i = document.createElement("i");
      i.style.background = c;
      sw.append(i);
    });

    const label = document.createElement("span");
    const b = document.createElement("b");
    b.textContent = name;
    const small = document.createElement("small");
    small.textContent = t[10];
    label.append(b, small);

    btn.append(sw, label);
    btn.addEventListener("click", () => renderTheme(name));
    group.append(btn);
  }

  // arrow keys, Home and End move through all of them, like any radio group
  picker.addEventListener("keydown", (event) => {
    const from = event.target.closest(".theme-option");
    if (!from) return;
    const options = [...picker.querySelectorAll(".theme-option")];
    const here = options.indexOf(from);
    const steps = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 };
    let next;
    if (event.key in steps) next = options[(here + steps[event.key] + options.length) % options.length];
    else if (event.key === "Home") next = options[0];
    else if (event.key === "End") next = options[options.length - 1];
    else return;
    event.preventDefault();
    renderTheme(next.dataset.theme);
    next.focus();
  });

  const saved = store.get("dotcom-theme");
  renderTheme(THEMES[saved] ? saved : "soft-silver");
}

/* ── docs: the contents column marks the section you're reading ──── */

const toc = $(".toc");
if (toc && "IntersectionObserver" in window) {
  const links = new Map(
    [...toc.querySelectorAll('a[href^="#"]')].map((a) => [a.getAttribute("href").slice(1), a]),
  );
  const visible = new Set();
  const mark = () => {
    // the first section, in page order, that is on screen; before any is, the first
    const id = [...links.keys()].find((key) => visible.has(key)) || (scrollY < 200 ? [...links.keys()][0] : null);
    if (!id) return;
    links.forEach((a, key) => {
      if (key === id) a.setAttribute("aria-current", "true");
      else a.removeAttribute("aria-current");
    });
  };
  const watch = new IntersectionObserver((entries) => {
    entries.forEach((e) => (e.isIntersecting ? visible.add(e.target.id) : visible.delete(e.target.id)));
    mark();
  }, { rootMargin: "-10% 0px -70% 0px" });
  links.forEach((_, id) => {
    const section = document.getElementById(id);
    if (section) watch.observe(section);
  });
  mark();
}
