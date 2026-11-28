/**
 * Main application controller for the Self-Similar Calabi–Yau Visualizer.
 * Connects the exact math engine, Three.js studio stages, SVG pullback tower,
 * (μ_D)⁴ deck dials, Lean 4 proof ledger, and Hayami Glass Lab tone transitions.
 */

import { buildLaurentSlice } from "./math/laurent.js";
import { buildFermatQuinticSlice } from "./math/fermat.js";
import { buildLocalPullbackPatch, towerInvariants } from "./math/pullback.js";
import { CalabiYauStage } from "./visual/scene-stage.js";
import { renderDeckDials, renderPullbackTowerSVG } from "./visual/tower-diagram.js";
import { initHGLChrome, renderSpeckle, triggerSteppedWipe } from "./visual/hgl-runtime.js";

const REPO_FORMAL_BASE =
  "https://github.com/Akari-H-111/self-similar-calabi-yau-visualizer/blob/main/formal/SelfSimilarCY/";

const LEAN_MODULES = [
  {
    id: "Torus",
    file: "Torus.lean",
    title: "Complex 4-Torus & Power Iteration",
    summary: "P_D^[n] = P_(D^n) on ℂ⁴ and T = (ℂˣ)⁴",
    snippet: `theorem torusCoordinatePower_iterate (D n : ℕ) :
    (torusCoordinatePower D)^[n] = torusCoordinatePower (D ^ n)

def torusCoordinatePowerHom (D : ℕ) : Torus4 →* Torus4`,
  },
  {
    id: "Superpotential",
    file: "Superpotential.lean",
    title: "Laurent W_κ, Pullback Tower & Quadratic Lift",
    summary: "f_N(P_D z) = f_(DN)(z), X_n = P_(D^n)⁻¹(X₀), exact quadratic lift",
    snippet: `theorem stationaryLaurent_torusCoordinatePower
    (κ lambda : ℂ) (N D : ℕ) (z : Torus4) :
    stationaryLaurent κ lambda N (torusCoordinatePower D z) =
      stationaryLaurent κ lambda (D * N) z

theorem quadraticLift_iff_mem_baseFiber (κ lambda : ℂ) (z : Torus4) :
    z ∈ baseFiber κ lambda ↔
      (z 3 : ℂ) ^ 2 - (lambda - z 0 - z 1 - z 2) * z 3 +
        κ / (z 0 * z 1 * z 2) = 0`,
  },
  {
    id: "CriticalLocus",
    file: "CriticalLocus.lean",
    title: "Critical Locus & Discriminant λ⁵ = 5⁵ κ",
    summary: "Diagonal critical points a⁵ = κ and regular-regime surjectivity",
    snippet: `theorem exists_critical_on_level_iff_discriminant
    {κ lambda : ℂ} (hκ : κ ≠ 0) :
    (∃ z : Torus4, laurentW κ z = lambda ∧ IsLaurentCritical κ z) ↔
      lambda ^ 5 = (5 : ℂ) ^ 5 * κ

theorem laurentTotalDifferential_surjective_on_baseFiber
    (hz : z ∈ baseFiber κ lambda)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    Function.Surjective (laurentTotalDifferential κ z)`,
  },
  {
    id: "TowerRegularity",
    file: "TowerRegularity.lean",
    title: "Global Tower Regularity & 3-Fold Charts",
    summary: "det(dP_D) = D⁴∏zᵢ^(D-1) ≠ 0, dim_ℂ T_z X_n = 3 at every depth n",
    snippet: `theorem det_coordinatePowerDifferential (D : ℕ) (x : Point4) :
    LinearMap.det (coordinatePowerDifferential D x).toLinearMap =
      (D : ℂ) ^ 4 * ∏ i : Fin 4, x i ^ (D - 1)

theorem finrank_ker_stationaryTotalDifferential
    (hD : 0 < D) (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    Module.finrank ℂ (LinearMap.ker (stationaryTotalDifferential D κ n z).toLinearMap) = 3`,
  },
  {
    id: "CoveringDeck",
    file: "CoveringDeck.lean",
    title: "Unramified D⁴ Covering Map & (μ_D)⁴ Deck Group",
    summary: "IsCoveringMap on T and q_n : X_(n+1) → X_n with D^(4n) sheets",
    snippet: `theorem isCoveringMap_torusCoordinatePower {D : ℕ} (hD : 0 < D) :
    IsCoveringMap (torusCoordinatePower D)

theorem isCoveringMap_towerStepMap
    {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ) :
    IsCoveringMap (towerStepMap D κ lambda n)

theorem natCard_towerCompositeMap_fiber
    {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ) (y : baseFiber κ lambda) :
    Nat.card {x : concreteLevel D κ lambda n // towerCompositeMap D κ lambda n x = y} = D ^ (4 * n)`,
  },
  {
    id: "LogMetric",
    file: "LogMetric.lean",
    title: "Logarithmic Metric Self-Similarity P_D* g_log = D² g_log",
    summary: "Exact D² pullback, torus isometry, and exp₄ flat Euclidean cover",
    snippet: `theorem pullbackLogMetric_eq_sq_mul (D : ℕ) (z : Torus4) (u v : Point4) :
    pullbackLogMetric D z u v = (D : ℂ) ^ 2 * logMetric z u v

theorem localLogInverseBranch_exact_scaling
    {D : ℕ} (hD : 0 < D) (k : Fin 4 → ℤ) (w w₀ : Point4) (i : Fin 4) :
    (D : ℂ) * (localLogInverseBranch D k w i - localLogInverseBranch D k w₀ i) =
      w i - w₀ i`,
  },
  {
    id: "CalabiYauForm",
    file: "CalabiYauForm.lean",
    title: "Calabi–Yau Holomorphic 3-Form & D⁴ Pullback",
    summary: "Nonvanishing Poincaré residue ω_{X_n} with P_D* ω_{X_n} = D⁴ ω_{X_(n+1)}",
    snippet: `theorem towerCalabiYauForm_ne_zero
    (hD : 0 < D) (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    towerCalabiYauForm hD hz hreg ≠ 0

theorem towerCalabiYauForm_pullback :
    (towerCalabiYauForm hD hzn hreg).compLinearMap (towerStepTangentMap D κ n z) =
      (D : ℂ) ^ 4 • towerCalabiYauForm hD hzn1 hreg`,
  },
  {
    id: "FermatSlice",
    file: "FermatSlice.lean",
    title: "Fermat Quintic 25-Patch Cross-Section",
    summary: "Exact membership 1 + ∑ zᵢ⁵ = 0 for all 25 Hanson patches",
    snippet: `theorem fermatQuintic_fermatPatchPoint (k₁ k₂ : Fin 5) (theta xi : ℝ) :
    fermatQuintic (fermatPatchPoint k₁ k₂ theta xi) = 0`,
  },
];

const state = {
  tone: "atrium",
  mode: "laurent", // "laurent" | "fermat" | "microscope"
  // Laurent parameters
  kappa: 1.0,
  lambda: 6.2,
  r1: 1.0,
  // Fermat parameters
  projAngleDeg: 0,
  xiWindow: 1.15,
  fermatPatch: null, // null = all 25
  // Microscope & Tower parameters
  microSource: "laurent",
  D: 2,
  depth: 2,
  crossFade: 0.55,
  rootMultiIndex: [0, 0, 0, 0],
  // Display flags
  showWireframe: true,
  autoRotate: true,
  selectedProofId: "LogMetric",
  // Cached slices
  laurentSlice: null,
  fermatSlice: null,
};

function fmtExp(val) {
  if (!Number.isFinite(val)) return "—";
  if (val === 0) return "0.00e+0";
  return val.toExponential(2);
}

function fmtBig(n) {
  const s = n.toString();
  if (s.length <= 9) return Number(n).toLocaleString("en-US");
  return `${s[0]}.${s.slice(1, 3)}×10^${s.length - 1}`;
}

function init() {
  initHGLChrome();

  // Initialize Hero 3D Specimen (Fermat Quintic spinning in frosted glass frame)
  const heroContainer = document.getElementById("hero-canvas");
  const heroSlice = buildFermatQuinticSlice({ thetaSegments: 16, xiSegments: 9, xiWindow: 1.12 });
  const heroStage = new CalabiYauStage(heroContainer, {
    isHero: true,
    showGrid: false,
    autoRotate: true,
  });
  heroStage.showFermatQuintic(heroSlice, { showWireframe: true });
  const heroChip = document.getElementById("hero-residual-chip");
  if (heroChip) heroChip.textContent = `Max |Res| ${fmtExp(heroSlice.maxResidual)}`;

  // Initialize Full Studio 3D Stage
  const studioContainer = document.getElementById("studio-canvas");
  const studioStage = new CalabiYauStage(studioContainer, {
    isHero: false,
    showGrid: true,
    autoRotate: true,
  });

  function recomputeLaurent() {
    state.laurentSlice = buildLaurentSlice({
      kappa: state.kappa,
      lambda: state.lambda,
      r1: state.r1,
      r2: 1.0,
      thetaSegments: 84,
      phiSegments: 52,
    });
  }

  function recomputeFermat() {
    state.fermatSlice = buildFermatQuinticSlice({
      thetaSegments: 18,
      xiSegments: 10,
      xiWindow: state.xiWindow,
      projAngle: (state.projAngleDeg * Math.PI) / 180,
    });
  }

  function renderStudio() {
    const scopeChip = document.getElementById("studio-scope-chip");
    const projChip = document.getElementById("studio-proj-chip");
    const dockTitle = document.getElementById("dock-title");
    const dockNote = document.getElementById("dock-note");
    const hudRes = document.getElementById("hud-residual");
    const hudDiscLabel = document.getElementById("hud-disc-label");
    const hudRegime = document.getElementById("hud-regime-chip");

    document.getElementById("controls-laurent").hidden = state.mode !== "laurent";
    document.getElementById("controls-fermat").hidden = state.mode !== "fermat";
    document.getElementById("controls-microscope").hidden = state.mode !== "microscope";

    document.querySelectorAll("[data-mode]").forEach((btn) => {
      btn.setAttribute("aria-selected", String(btn.getAttribute("data-mode") === state.mode));
    });

    if (state.mode === "laurent") {
      if (!state.laurentSlice) recomputeLaurent();
      studioStage.showLaurentSlice(state.laurentSlice, { showWireframe: state.showWireframe });

      const disc = state.laurentSlice.discriminant;
      hudRes.textContent = fmtExp(state.laurentSlice.maxResidual);
      hudDiscLabel.textContent = `|Δ| = ${disc.magnitude < 1e-6 ? "0.00" : disc.magnitude.toFixed(1)}`;
      if (disc.isRegular) {
        hudRegime.className = "hgl-chip hgl-chip--mint";
        hudRegime.textContent = "Smooth Fiber";
      } else {
        hudRegime.className = "hgl-chip hgl-chip--coral";
        hudRegime.textContent = "Singular Conifold";
      }

      scopeChip.textContent = "Exact 2D Torus Slice";
      projChip.textContent = "Axes (Re z₁, Re z₄, Im z₁)";
      dockTitle.textContent = "LAURENT SUPERPOTENTIAL W_κ";
      dockNote.textContent =
        "Both quadratic roots z₄ are drawn over S¹ × S¹. Move λ toward 5.00 to approach the conifold discriminant Δ = λ⁵ − 5⁵κ = 0.";
    } else if (state.mode === "fermat") {
      if (!state.fermatSlice) recomputeFermat();
      studioStage.showFermatQuintic(state.fermatSlice, {
        selectedBranch: state.fermatPatch,
        showWireframe: state.showWireframe,
      });

      hudRes.textContent = fmtExp(state.fermatSlice.maxResidual);
      hudDiscLabel.textContent = "z₁⁵ + z₂⁵ = 1";
      hudRegime.className = "hgl-chip hgl-chip--mint";
      hudRegime.textContent = "25 Exact";

      scopeChip.textContent = "25 Phase Patches";
      projChip.textContent = `4D Angle α = ${state.projAngleDeg}°`;
      dockTitle.textContent = "FERMAT QUINTIC CROSS-SECTION";
      dockNote.textContent =
        "Each facet corresponds to a fifth-root pair (k₁, k₂) ∈ {0..4}² solving 1 + z₁⁵ + z₂⁵ + (−1)⁵ + (−1)⁵ = 0.";
    } else {
      const srcSlice =
        state.microSource === "fermat"
          ? (state.fermatSlice || (recomputeFermat(), state.fermatSlice))
          : (state.laurentSlice || (recomputeLaurent(), state.laurentSlice));

      const patch = buildLocalPullbackPatch(srcSlice, {
        branch: 0,
        iCenter: state.microSource === "fermat" ? 9 : 18,
        jCenter: state.microSource === "fermat" ? 5 : 14,
        radius: state.microSource === "fermat" ? 2 : 6,
        D: state.D,
        rootMultiIndex: state.rootMultiIndex,
      });

      studioStage.showLocalPullbackPatch(patch, { crossFade: state.crossFade });
      hudRes.textContent = fmtExp(Math.max(patch.maxPowerError, patch.maxInheritedResidual));
      hudDiscLabel.textContent = `|D·Δw₁ − Δw₀| ${fmtExp(patch.maxLogScaleError)}`;
      hudRegime.className = "hgl-chip hgl-chip--mint";
      hudRegime.textContent = `1/${state.D} Exact Match`;

      scopeChip.textContent = "Local Log Chart";
      projChip.textContent = `Scaled Child D·Δw (D=${state.D})`;
      dockTitle.textContent = "1/D PULLBACK MICROSCOPE";
      dockNote.textContent =
        "Aqua wireframe is the parent patch X₀ in log coordinates. Violet glass is the X₁ inverse branch scaled by D; both coincide identically.";
    }
  }

  function renderTowerAndDeck() {
    const inv = towerInvariants(state.D, state.depth);

    document.getElementById("stat-degree").textContent = fmtBig(inv.stepDegree);
    document.getElementById("stat-metric").textContent = `${fmtBig(inv.metricScaleStep)}×`;
    document.getElementById("stat-cy-form").textContent = `${fmtBig(inv.stepDegree)} · ω`;

    document.getElementById("tower-depth-label").textContent = `n = ${state.depth}`;
    document.getElementById("inv-eq").innerHTML = `f<sub>${fmtBig(inv.totalExponent)}</sub>(z) = 0`;
    document.getElementById("inv-exp").textContent = fmtBig(inv.totalExponent);
    document.getElementById("inv-sheets").textContent = fmtBig(inv.totalSheets);
    document.getElementById("inv-metric").textContent = `${fmtBig(inv.metricScaleTotal)}×`;

    const tupleText = `(${state.rootMultiIndex.join(", ")})`;
    document.getElementById("deck-tuple-chip").textContent = `k = ${tupleText}`;
    document.getElementById("val-micro-root").textContent = tupleText;
    document.getElementById("val-micro-d").textContent = `D = ${state.D} (${state.D ** 4} sheets)`;

    // Sync D buttons across both Microscope and Tower sections
    document.querySelectorAll("[data-d], [data-tower-d]").forEach((btn) => {
      const val = Number(btn.getAttribute("data-d") || btn.getAttribute("data-tower-d"));
      btn.setAttribute("aria-pressed", String(val === state.D));
    });

    renderPullbackTowerSVG(document.getElementById("tower-svg"), {
      D: state.D,
      activeDepth: state.depth,
      maxDepth: 4,
      onSelectDepth: (n) => {
        state.depth = n;
        renderTowerAndDeck();
      },
    });

    renderDeckDials(document.getElementById("deck-dials"), {
      D: state.D,
      rootMultiIndex: state.rootMultiIndex,
      onChangeRoot: (nextTuple) => {
        state.rootMultiIndex = nextTuple;
        renderTowerAndDeck();
        if (state.mode === "microscope") renderStudio();
      },
    });
  }

  function renderProofLedger() {
    const tbody = document.getElementById("proof-tbody");
    tbody.textContent = "";

    for (const mod of LEAN_MODULES) {
      const tr = document.createElement("tr");
      tr.className = `cy-proof-row${mod.id === state.selectedProofId ? " is-selected" : ""}`;
      tr.tabIndex = 0;
      tr.innerHTML = `
        <td><strong>${mod.file}</strong></td>
        <td>${mod.title}</td>
        <td class="num"><span class="hgl-chip hgl-chip--mint">Proved</span></td>
      `;
      const selectMod = () => {
        state.selectedProofId = mod.id;
        renderProofLedger();
      };
      tr.addEventListener("click", selectMod);
      tr.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          selectMod();
        }
      });
      tbody.appendChild(tr);
    }

    const active = LEAN_MODULES.find((m) => m.id === state.selectedProofId) || LEAN_MODULES[0];
    document.getElementById("term-filename").textContent = `SelfSimilarCY/${active.file}`;
    document.getElementById("term-summary").textContent = active.summary;
    document.getElementById("term-code").textContent = active.snippet;
    document.getElementById("term-github-link").href = `${REPO_FORMAL_BASE}${active.file}`;
  }

  // ---- Wire Controls ----
  // Tone Switcher with HGL Stepped Wipe
  document.querySelectorAll("[data-tone-btn]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const nextTone = btn.getAttribute("data-tone-btn");
      if (nextTone === state.tone) return;
      state.tone = nextTone;
      triggerSteppedWipe(() => {
        document.documentElement.setAttribute("data-tone", nextTone);
        document.querySelectorAll("[data-tone-btn]").forEach((b) => {
          b.setAttribute("aria-pressed", String(b.getAttribute("data-tone-btn") === nextTone));
        });
        const sp = document.getElementById("hero-speckle");
        if (sp) renderSpeckle(sp, { band: [0.46, 0.96, 0.98, 0.06, 0.16], n: 36, seed: 23, scale: 1.05, tone: nextTone });
      });
    });
  });

  // Mode Tabs
  document.querySelectorAll("[data-mode]").forEach((tab) => {
    tab.addEventListener("click", () => {
      state.mode = tab.getAttribute("data-mode");
      renderStudio();
    });
  });

  // Laurent Sliders
  const sliderLambda = document.getElementById("slider-lambda");
  const sliderKappa = document.getElementById("slider-kappa");
  const sliderR1 = document.getElementById("slider-r1");

  const updateLaurentFromSliders = () => {
    state.lambda = Number(sliderLambda.value);
    state.kappa = Number(sliderKappa.value);
    state.r1 = Number(sliderR1.value);
    document.getElementById("val-lambda").textContent = state.lambda.toFixed(2);
    document.getElementById("val-kappa").textContent = state.kappa.toFixed(2);
    document.getElementById("val-r1").textContent = state.r1.toFixed(2);
    recomputeLaurent();
    renderStudio();
  };
  sliderLambda.addEventListener("input", updateLaurentFromSliders);
  sliderKappa.addEventListener("input", updateLaurentFromSliders);
  sliderR1.addEventListener("input", updateLaurentFromSliders);

  document.getElementById("btn-conifold").addEventListener("click", () => {
    sliderKappa.value = "1.00";
    sliderLambda.value = "5.00";
    updateLaurentFromSliders();
  });

  document.getElementById("btn-magnify-laurent").addEventListener("click", () => {
    state.microSource = "laurent";
    state.mode = "microscope";
    syncMicroSourceButtons();
    renderStudio();
  });

  // Fermat Controls
  const sliderProj = document.getElementById("slider-proj-angle");
  const sliderXi = document.getElementById("slider-xi");

  const updateFermatFromSliders = () => {
    state.projAngleDeg = Number(sliderProj.value);
    state.xiWindow = Number(sliderXi.value);
    document.getElementById("val-proj-angle").textContent = `${state.projAngleDeg}°`;
    document.getElementById("val-xi").textContent = state.xiWindow.toFixed(2);
    recomputeFermat();
    renderStudio();
  };
  sliderProj.addEventListener("input", updateFermatFromSliders);
  sliderXi.addEventListener("input", updateFermatFromSliders);

  document.querySelectorAll("[data-fpatch]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const val = btn.getAttribute("data-fpatch");
      state.fermatPatch = val === "all" ? null : Number(val);
      document.getElementById("val-fermat-patch").textContent =
        val === "all" ? "All 25" : btn.textContent;
      document.querySelectorAll("[data-fpatch]").forEach((b) => {
        b.setAttribute("aria-pressed", String(b === btn));
      });
      renderStudio();
    });
  });

  document.getElementById("btn-magnify-fermat").addEventListener("click", () => {
    state.microSource = "fermat";
    state.mode = "microscope";
    syncMicroSourceButtons();
    renderStudio();
  });

  // Microscope Controls
  function syncMicroSourceButtons() {
    document.getElementById("val-micro-source").textContent =
      state.microSource === "fermat" ? "Fermat Quintic" : "Laurent X₀";
    document.querySelectorAll("[data-micro-src]").forEach((b) => {
      b.setAttribute("aria-pressed", String(b.getAttribute("data-micro-src") === state.microSource));
    });
  }

  document.querySelectorAll("[data-micro-src]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.microSource = btn.getAttribute("data-micro-src");
      syncMicroSourceButtons();
      renderStudio();
    });
  });

  const handleDChange = (newD) => {
    state.D = newD;
    state.rootMultiIndex = state.rootMultiIndex.map((k) => k % newD);
    renderTowerAndDeck();
    if (state.mode === "microscope") renderStudio();
  };

  document.querySelectorAll("[data-d], [data-tower-d]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const val = Number(btn.getAttribute("data-d") || btn.getAttribute("data-tower-d"));
      handleDChange(val);
    });
  });

  const sliderFade = document.getElementById("slider-fade");
  sliderFade.addEventListener("input", () => {
    const pct = Number(sliderFade.value);
    state.crossFade = pct / 100;
    document.getElementById("val-fade").textContent = `${pct}%`;
    studioStage.setCrossFade(state.crossFade);
  });

  // Dock Collapse Toggle
  const dock = document.getElementById("studio-dock");
  const dockToggle = document.getElementById("dock-toggle");
  dockToggle.addEventListener("click", () => {
    const collapsed = dock.classList.toggle("is-collapsed");
    dockToggle.textContent = collapsed ? "Show" : "Hide";
    dockToggle.setAttribute("aria-expanded", String(!collapsed));
  });

  // Camera Presets
  document.querySelectorAll("[data-cam]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const cam = btn.getAttribute("data-cam");
      if (cam === "wire") {
        state.showWireframe = !state.showWireframe;
        btn.setAttribute("aria-pressed", String(state.showWireframe));
        btn.classList.toggle("is-active", state.showWireframe);
        renderStudio();
        return;
      }
      document.querySelectorAll('[data-cam="iso"], [data-cam="top"], [data-cam="side"]').forEach((b) => {
        b.classList.toggle("is-active", b === btn);
      });
      if (cam === "iso") studioStage.flyTo([3.6, 2.35, 4.2]);
      if (cam === "top") studioStage.flyTo([0.01, 5.4, 0.01]);
      if (cam === "side") studioStage.flyTo([5.2, 0.35, 0.01]);
    });
  });

  const btnSpin = document.getElementById("btn-spin");
  btnSpin.addEventListener("click", () => {
    state.autoRotate = !state.autoRotate;
    studioStage.setAutoRotate(state.autoRotate);
    btnSpin.setAttribute("aria-pressed", String(state.autoRotate));
    btnSpin.classList.toggle("is-active", state.autoRotate);
  });

  // Active nav highlight on scroll
  const navLinks = [...document.querySelectorAll(".cy-nav__link")];
  const sections = navLinks.map((a) => document.querySelector(a.getAttribute("href"))).filter(Boolean);
  if ("IntersectionObserver" in window) {
    const navIO = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            navLinks.forEach((a) => {
              a.classList.toggle("is-active", a.getAttribute("href") === `#${entry.target.id}`);
            });
          }
        }
      },
      { rootMargin: "-35% 0px -55% 0px" }
    );
    sections.forEach((sec) => navIO.observe(sec));
  }

  // Initial Render
  recomputeLaurent();
  renderStudio();
  renderTowerAndDeck();
  renderProofLedger();
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", init);
} else {
  init();
}
