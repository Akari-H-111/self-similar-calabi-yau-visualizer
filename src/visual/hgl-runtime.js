/**
 * Hayami Glass Lab runtime helpers (ES module).
 * Speckle scatter, outlined typographic wall, beat rail, equalizer, stepped wipe,
 * tone switcher, and scroll-reveal choreography.
 */

const PALETTES = {
  atrium: ["signal", "iris", "amber", "coral", "mint"],
  ledger: ["iris", "coral", "signal", "ink-faint"],
  terminal: ["mint", "signal", "ink-mute"],
};

function mulberry32(seed) {
  let s = seed | 0;
  return () => {
    s = (s + 0x6d2b79f5) | 0;
    let t = Math.imul(s ^ (s >>> 15), 1 | s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function renderWall(host, text, rows = 4) {
  if (!host) return;
  host.textContent = "";
  for (let r = 0; r < rows; r++) {
    const row = document.createElement("div");
    row.className = "hgl-wall__row";
    let unit = "";
    for (let k = 0; k < 6; k++) unit += `<span>${text}</span>`;
    row.innerHTML = unit + unit;
    row.style.animationDuration = `${56 + r * 8}s`;
    host.appendChild(row);
  }
}

export function renderSpeckle(host, options = {}) {
  if (!host) return;
  const tone = options.tone || document.documentElement.getAttribute("data-tone") || "atrium";
  const palette = PALETTES[tone] || PALETTES.atrium;
  const W = host.clientWidth || host.parentElement?.clientWidth || 1120;
  const H = host.clientHeight || host.parentElement?.clientHeight || 680;
  const m = Math.min(W, H);
  const rand = mulberry32(options.seed ?? 17);
  const count = options.n ?? 34;
  const scale = options.scale ?? 1.0;
  const band = options.band || [0.48, 0.96, 0.98, 0.08, 0.17];
  const bx0 = band[0] * W;
  const by0 = band[1] * H;
  const bx1 = band[2] * W;
  const by1 = band[3] * H;
  const hw = band[4] * m;
  const dx = bx1 - bx0;
  const dy = by1 - by0;
  const len = Math.hypot(dx, dy) || 1;

  const items = [];
  let tries = 0;
  let ci = Math.floor(rand() * palette.length);

  while (items.length < count && tries++ < count * 70) {
    const isSeg = rand() < 0.42;
    const size = isSeg
      ? (28 + rand() * 44) * scale
      : (5 + Math.pow(rand(), 1.6) * 6) * scale;
    const th = isSeg ? (5 + rand() * 3) * scale : 0;
    const u = rand();
    const v = ((rand() + rand() + rand() - 1.5) / 1.5) * hw;
    const x = bx0 + dx * u - (dy / len) * v;
    const y = by0 + dy * u + (dx / len) * v;
    const ang = isSeg ? -38 + (rand() - 0.5) * 24 : 0;
    const ext = isSeg ? size * 0.36 : size;

    let ok = true;
    for (const q of items) {
      const qe = q.isSeg ? q.size * 0.36 : q.size;
      if (Math.hypot(x - q.x, y - q.y) < (ext + qe) * 1.4) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;

    ci = (ci + 1 + (rand() < 0.35 ? 1 : 0)) % palette.length;
    items.push({ isSeg, x, y, size, th, ang, col: palette[ci], ph: rand() * Math.PI * 2 });
  }

  host.textContent = "";
  for (const it of items) {
    const el = document.createElement("i");
    el.className = `hgl-sp ${it.isSeg ? "hgl-sp--seg" : "hgl-sp--dot"}`;
    el.style.setProperty("--x", `${((it.x / W) * 100).toFixed(2)}%`);
    el.style.setProperty("--y", `${((it.y / H) * 100).toFixed(2)}%`);
    el.style.setProperty("--c", `var(--hgl-${it.col})`);
    if (it.isSeg) {
      el.style.setProperty("--l", `${it.size.toFixed(1)}px`);
      el.style.setProperty("--th", `${it.th.toFixed(1)}px`);
      el.style.setProperty("--a", `${it.ang.toFixed(1)}deg`);
    } else {
      el.style.setProperty("--s", `${(it.size * 2).toFixed(1)}px`);
    }
    el.style.setProperty("--dur", `${(7 + (it.ph % 3) * 2).toFixed(1)}s`);
    el.style.setProperty("--del", `${(-it.ph).toFixed(2)}s`);
    el.style.setProperty("--dx", `${(Math.cos(it.ph) * 4).toFixed(1)}px`);
    el.style.setProperty("--dy", `${(Math.sin(it.ph * 1.7) * 4).toFixed(1)}px`);
    host.appendChild(el);
  }
}

export function renderRail(host) {
  if (!host) return;
  host.classList.add("hgl-rail", "hgl-rail--live");
  host.textContent = "";
  for (let i = 0; i < 16; i++) {
    const seg = document.createElement("i");
    seg.style.setProperty("--i", String(i));
    host.appendChild(seg);
  }
}

export function renderEqualizer(host, bars = 18, seed = 11) {
  if (!host) return;
  host.classList.add("hgl-eq");
  host.textContent = "";
  let s = seed >>> 0;
  for (let i = 0; i < bars; i++) {
    s = (s * 1664525 + 1013904223) >>> 0;
    const b = document.createElement("i");
    b.style.setProperty("--i", String(i));
    b.style.animationDuration = `${(0.55 + ((s % 1000) / 1000) * 0.85).toFixed(2)}s`;
    host.appendChild(b);
  }
}

export function triggerSteppedWipe(onMid) {
  const reduced = window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches;
  if (reduced) {
    onMid?.();
    return;
  }
  const wipe = document.createElement("div");
  wipe.className = "hgl-wipe";
  wipe.style.setProperty("--n", "7");
  for (let k = 0; k < 7; k++) {
    const band = document.createElement("i");
    band.style.setProperty("--k", String(k));
    wipe.appendChild(band);
  }
  document.body.appendChild(wipe);
  void wipe.offsetWidth;
  wipe.classList.add("is-run");
  window.setTimeout(() => onMid?.(), 410);
  window.setTimeout(() => wipe.remove(), 1450);
}

export function initHGLChrome() {
  document.querySelectorAll("[data-hgl-wall]").forEach((el) => {
    renderWall(el, el.getAttribute("data-hgl-wall"), Number(el.getAttribute("data-rows")) || 4);
  });
  document.querySelectorAll("[data-hgl-rail]").forEach((el) => renderRail(el));
  document.querySelectorAll("[data-hgl-eq]").forEach((el) => {
    renderEqualizer(el, Number(el.getAttribute("data-hgl-eq")) || 18);
  });
  document.querySelectorAll("[data-hgl-speckle]").forEach((el) => {
    try {
      renderSpeckle(el, JSON.parse(el.getAttribute("data-hgl-speckle") || "{}"));
    } catch {
      renderSpeckle(el, {});
    }
  });

  // Tactile local ripple ring on HGL buttons and tabs
  document.addEventListener("pointerdown", (e) => {
    const target = e.target.closest?.(".hgl-btn, .hgl-tab");
    if (!target) return;
    target.classList.remove("is-ringing");
    void target.offsetWidth;
    target.classList.add("is-ringing");
    target.addEventListener(
      "animationend",
      () => target.classList.remove("is-ringing"),
      { once: true }
    );
  });

  // Scroll-reveal choreography (tolerant margin + instant reveal for visible/scrolled-past items)
  const revealNodes = [...document.querySelectorAll(".hgl-reveal")];
  const revealVisible = () => {
    const vh = window.innerHeight || 900;
    for (const n of revealNodes) {
      const rect = n.getBoundingClientRect();
      if (rect.top < vh + 120) n.classList.add("is-in");
    }
  };
  if ("IntersectionObserver" in window) {
    const io = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-in");
            io.unobserve(entry.target);
          }
        }
      },
      { threshold: 0.01, rootMargin: "120px 0px" }
    );
    revealNodes.forEach((n) => io.observe(n));
    window.addEventListener("scroll", revealVisible, { passive: true });
    revealVisible();
  } else {
    revealNodes.forEach((n) => n.classList.add("is-in"));
  }
}
