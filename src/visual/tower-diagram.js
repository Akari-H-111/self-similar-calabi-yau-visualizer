/**
 * Interactive SVG Pullback Tower (X₀ ← X₁ ← X₂ ← ... ← X_n)
 * and 4-channel (μ_D)⁴ Roots-of-Unity Deck Selector.
 */

const SVG_NS = "http://www.w3.org/2000/svg";

function svgEl(tag, attrs = {}, text = null) {
  const el = document.createElementNS(SVG_NS, tag);
  for (const [k, v] of Object.entries(attrs)) {
    el.setAttribute(k, String(v));
  }
  if (text !== null) el.textContent = text;
  return el;
}

export function renderPullbackTowerSVG(svgHost, { D, activeDepth, maxDepth = 4, onSelectDepth }) {
  if (!svgHost) return;
  svgHost.textContent = "";

  const levels = maxDepth + 1;
  const W = 760;
  const H = 228;
  svgHost.setAttribute("viewBox", `0 0 ${W} ${H}`);

  const padX = 78;
  const stepX = (W - padX * 2) / maxDepth;
  const cy = 112;

  // Background instrument axis line
  svgHost.appendChild(
    svgEl("line", {
      x1: padX,
      y1: cy,
      x2: W - padX,
      y2: cy,
      stroke: "#D2D2D7",
      "stroke-width": 1.5,
      "stroke-dasharray": "4 5",
    })
  );

  // Pullback arrows (X_{n+1} -> X_n) with D^4 sheet fan arcs
  for (let n = 0; n < maxDepth; n++) {
    const x0 = padX + n * stepX;
    const x1 = padX + (n + 1) * stepX;
    const isActiveEdge = n < activeDepth;

    // Fan of subtle covering sheet arcs (schematic representation of D^4 sheets)
    const fanCount = Math.min(7, D + 2);
    for (let s = 0; s < fanCount; s++) {
      const offset = (s - (fanCount - 1) / 2) * 11;
      const midX = (x0 + x1) * 0.5;
      const path = `M ${x1 - 30} ${cy} Q ${midX} ${cy + offset * 2.1} ${x0 + 30} ${cy}`;
      svgHost.appendChild(
        svgEl("path", {
          d: path,
          fill: "none",
          stroke: isActiveEdge ? "var(--hgl-accent)" : "#D2D2D7",
          "stroke-opacity": isActiveEdge ? (s === Math.floor(fanCount / 2) ? 0.9 : 0.28) : 0.4,
          "stroke-width": s === Math.floor(fanCount / 2) ? 2 : 1.1,
        })
      );
    }

    // Arrowhead pointing left (pullback projection q_n : X_{n+1} -> X_n)
    svgHost.appendChild(
      svgEl("polygon", {
        points: `${x0 + 32},${cy} ${x0 + 41},${cy - 5} ${x0 + 41},${cy + 5}`,
        fill: isActiveEdge ? "var(--hgl-accent-ink)" : "#AEAEB2",
      })
    );

    // Degree badge above edge
    const badgeX = (x0 + x1) * 0.5;
    svgHost.appendChild(
      svgEl("rect", {
        x: badgeX - 34,
        y: cy - 72,
        width: 68,
        height: 22,
        rx: 11,
        fill: isActiveEdge ? "var(--hgl-accent-tint)" : "#FFFFFF",
        stroke: isActiveEdge ? "var(--hgl-accent)" : "#E4E4E9",
        "stroke-width": 1,
      })
    );
    svgHost.appendChild(
      svgEl(
        "text",
        {
          x: badgeX,
          y: cy - 57,
          "text-anchor": "middle",
          fill: isActiveEdge ? "var(--hgl-accent-ink)" : "#636366",
          "font-family": "var(--hgl-font-mono)",
          "font-size": 10.5,
          "font-weight": 700,
          "letter-spacing": "0.08em",
        },
        `×${D ** 4} (D⁴)`
      )
    );

    // Metric scale label below edge
    svgHost.appendChild(
      svgEl(
        "text",
        {
          x: badgeX,
          y: cy + 68,
          "text-anchor": "middle",
          fill: "#636366",
          "font-family": "var(--hgl-font-mono)",
          "font-size": 10,
          "font-weight": 600,
        },
        `g_log × ${D * D}`
      )
    );
  }

  // Interactive level nodes X_0 .. X_max
  for (let n = 0; n < levels; n++) {
    const x = padX + n * stepX;
    const isCurrent = n === activeDepth;
    const isIncluded = n <= activeDepth;

    const g = svgEl("g", { class: "cy-tower-node", tabindex: 0, role: "button", "aria-label": `Select tower level X${n}` });

    if (isCurrent) {
      g.appendChild(
        svgEl("circle", {
          cx: x,
          cy,
          r: 36,
          fill: "var(--hgl-accent-tint)",
          "fill-opacity": 0.65,
        })
      );
    }

    g.appendChild(
      svgEl("circle", {
        cx: x,
        cy,
        r: 28,
        fill: isCurrent ? "var(--hgl-ink)" : "#FFFFFF",
        stroke: isCurrent ? "var(--hgl-ink)" : isIncluded ? "var(--hgl-accent)" : "#D2D2D7",
        "stroke-width": isCurrent ? 2 : 1.75,
      })
    );

    g.appendChild(
      svgEl(
        "text",
        {
          x,
          y: cy + 5,
          "text-anchor": "middle",
          fill: isCurrent ? "#FFFFFF" : "#1D1D1F",
          "font-family": "var(--hgl-font-math)",
          "font-style": "italic",
          "font-size": 19,
          "font-weight": 600,
        },
        `X${String.fromCharCode(0x2080 + n)}`
      )
    );

    // Exponent tag below node
    g.appendChild(
      svgEl(
        "text",
        {
          x,
          y: cy + 48,
          "text-anchor": "middle",
          fill: isCurrent ? "var(--hgl-ink)" : "#636366",
          "font-family": "var(--hgl-font-mono)",
          "font-size": 10,
          "font-weight": 700,
        },
        `N = ${D ** n}`
      )
    );

    // Smoothness / CY tag above node
    g.appendChild(
      svgEl(
        "text",
        {
          x,
          y: cy - 42,
          "text-anchor": "middle",
          fill: isCurrent ? "var(--hgl-accent-ink)" : "#AEAEB2",
          "font-family": "var(--hgl-font-mono)",
          "font-size": 9.5,
          "font-weight": 700,
          "letter-spacing": "0.12em",
        },
        n === 0 ? "BASE" : `DEPTH ${n}`
      )
    );

    g.addEventListener("click", () => onSelectDepth?.(n));
    g.addEventListener("keydown", (e) => {
      if (e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        onSelectDepth?.(n);
      }
    });

    svgHost.appendChild(g);
  }
}

/**
 * Renders 4 interactive unit-circle dials for the deck group element
 * (ζ_D^{k₁}, ζ_D^{k₂}, ζ_D^{k₃}, ζ_D^{k₄}) ∈ (μ_D)⁴.
 */
export function renderDeckDials(container, { D, rootMultiIndex, onChangeRoot }) {
  if (!container) return;
  container.textContent = "";

  const channelNames = ["z₁", "z₂", "z₃", "z₄"];

  for (let ch = 0; ch < 4; ch++) {
    const card = document.createElement("div");
    card.className = "cy-dial-card";

    const label = document.createElement("span");
    label.className = "hgl-label";
    label.textContent = `CHANNEL ${channelNames[ch]} · k${ch + 1}=${rootMultiIndex[ch]}`;

    const svg = svgEl("svg", { class: "cy-dial-svg", viewBox: "0 0 100 100" });

    // Unit circle and axes
    svg.appendChild(svgEl("circle", { cx: 50, cy: 50, r: 34, fill: "#FFFFFF", stroke: "#D2D2D7", "stroke-width": 1.25 }));
    svg.appendChild(svgEl("line", { x1: 12, y1: 50, x2: 88, y2: 50, stroke: "#E4E4E9", "stroke-width": 1 }));
    svg.appendChild(svgEl("line", { x1: 50, y1: 12, x2: 50, y2: 88, stroke: "#E4E4E9", "stroke-width": 1 }));

    // Active ray
    const selK = rootMultiIndex[ch] % D;
    const selAngle = (-2 * Math.PI * selK) / D;
    const sx = 50 + 34 * Math.cos(selAngle);
    const sy = 50 + 34 * Math.sin(selAngle);
    svg.appendChild(
      svgEl("line", {
        x1: 50,
        y1: 50,
        x2: sx,
        y2: sy,
        stroke: "var(--hgl-accent)",
        "stroke-width": 2,
      })
    );

    // D roots of unity clickable dots
    for (let k = 0; k < D; k++) {
      const ang = (-2 * Math.PI * k) / D;
      const rx = 50 + 34 * Math.cos(ang);
      const ry = 50 + 34 * Math.sin(ang);
      const isSelected = k === selK;

      const dot = svgEl("circle", {
        class: "cy-dial-dot",
        cx: rx,
        cy: ry,
        r: isSelected ? 6.5 : 4.5,
        fill: isSelected ? "var(--hgl-ink)" : "#FFFFFF",
        stroke: isSelected ? "var(--hgl-accent)" : "#636366",
        "stroke-width": isSelected ? 2.5 : 1.5,
      });

      dot.addEventListener("click", () => {
        const next = [...rootMultiIndex];
        next[ch] = k;
        onChangeRoot?.(next);
      });
      svg.appendChild(dot);
    }

    const phaseText = document.createElement("span");
    phaseText.className = "hgl-label";
    phaseText.style.color = "var(--hgl-ink-soft)";
    phaseText.textContent = selK === 0 ? "1 (0°)" : `exp(2πi·${selK}/${D})`;

    card.appendChild(label);
    card.appendChild(svg);
    card.appendChild(phaseText);
    container.appendChild(card);
  }
}
