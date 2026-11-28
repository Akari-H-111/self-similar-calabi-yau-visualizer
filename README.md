# Self-Similar Calabi–Yau Visualizer

An interactive 3D studio and a complete Lean 4 formalization for the coordinate-power Calabi–Yau pullback tower on the complex four-torus.

**Live site:** https://akari-h-111.github.io/self-similar-calabi-yau-visualizer/

**Preprint:** Akari Hayami and Jian-Yu Huang, *Self-Similar Calabi–Yau Pullback Towers on the Complex Four-Torus: Complete Lean 4 Formalization and Multi-View Geometry* (2026). Zenodo, [doi:10.5281/zenodo.24621337](https://doi.org/10.5281/zenodo.24621337). Also on [ResearchGate](https://www.researchgate.net/publication/418469769).

## Mathematical system

Let $T = (\mathbb{C}^\times)^4$ be the complex four-dimensional algebraic torus.
We study the mirror Landau–Ginzburg superpotential

$$W_\kappa(z) = z_1 + z_2 + z_3 + z_4 + \frac{\kappa}{z_1 z_2 z_3 z_4}$$

and its level fiber $X_0 = W_\kappa^{-1}(\lambda)$.
For each integer $D \ge 2$, the coordinate-power map

$$P_D(z_1, z_2, z_3, z_4) = (z_1^D, z_2^D, z_3^D, z_4^D)$$

generates a recursive pullback tower $X_n = (P_D^n)^{-1}(X_0) = P_{D^n}^{-1}(X_0)$.
Every level $X_n$ is defined by the stationary Laurent equation $f_{D^n}(z) = 0$, where $f_N(z) = W_\kappa(z^N) - \lambda$.

When $\kappa = 0$ or $\lambda^5 \ne 5^5 \kappa$, every level $X_n$ in this tower has four properties that we prove in Lean 4:

- **Smoothness at every depth.** The total complex differential $df_{D^n}|_z$ is surjective at every point $z \in X_n$, and the tangent kernel has complex dimension $3$.
- **Unramified $D^4$-sheeted covering.** Each step $q_n : X_{n+1} \to X_n$ is a topological covering map with fiber cardinality $D^4$. The deck group $(\mu_D)^4$ acts freely and transitively on every fiber.
- **Exact metric self-similarity.** The canonical logarithmic metric $g_{\log}$ on $T$ satisfies $P_D^* g_{\log} = D^2 g_{\log}$, and every deck transformation is an exact isometry. Under $\exp_4 : \mathbb{C}^4 \to T$, local inverse branches contract Euclidean displacements by $1/D$.
- **Calabi–Yau holomorphic 3-form.** The Poincaré residue of $\Omega_T = \bigwedge_{i=1}^4 dz_i / z_i$ gives a canonical, nonvanishing holomorphic 3-form $\omega_{X_n}$ on every tangent space $T_z X_n$, and it pulls back by $P_D^* \omega_{X_n} = D^4 \omega_{X_{n+1}}$.

## Interactive 3D studio

The web application runs directly from static files with no build step, styled with the **Hayami Glass Lab** design system (`atrium`, `ledger`, and `terminal` tones).

- **Laurent Fiber $X_0$:** Draws both branches of the exact quadratic lift over $S^1 \times S^1$, with live sliders for $\lambda$, $\kappa$, and $r_1$ plus a real-time discriminant gauge for $\Delta = \lambda^5 - 5^5 \kappa$.
- **Fermat Quintic (25 patches):** Renders the Hanson (1994) cross-section $z_1^5 + z_2^5 = 1$ with interactive 4D projection rotation and single-patch isolation.
- **1/D Pullback Microscope:** Compares a local patch of $X_0$ against its rescaled inverse branch $D \cdot \Delta w$ on $X_1$ in normalized logarithmic coordinates.
- **Pullback Tower & Deck Dials:** Interactive SVG tower for depths $n = 0 \dots 4$ and four unit-circle dials that pick any deck element $(k_1, k_2, k_3, k_4) \in (\mu_D)^4$.

## Lean 4 formal verification

All proofs live under `formal/SelfSimilarCY/` and compile with Lean `v4.34.0` and pinned Mathlib with zero `sorry`, zero `axiom`, and zero `admit`.

| Module | Principal theorems |
| --- | --- |
| `Torus.lean` | `Torus4`, `coordinatePower_iterate`, `torusCoordinatePower_iterate`, `torusCoordinatePowerHom` |
| `Superpotential.lean` | `laurentW`, `stationaryLaurent_torusCoordinatePower`, `concreteLevel_eq_preimage_baseFiber`, `quadraticLift_iff_mem_baseFiber` |
| `CriticalLocus.lean` | `exists_critical_on_level_iff_discriminant`, `laurentTotalDifferential_surjective_on_baseFiber` |
| `TowerRegularity.lean` | `det_coordinatePowerDifferential`, `stationaryTotalDifferential_surjective_on_tower`, `finrank_ker_stationaryTotalDifferential`, `towerRegularImplicitChart` |
| `CoveringDeck.lean` | `natCard_torusPowerFiber`, `natCard_towerCompositeMap_fiber`, `isCoveringMap_torusCoordinatePower`, `isCoveringMap_towerStepMap` |
| `LogMetric.lean` | `pullbackLogMetric_eq_sq_mul`, `logMetric_torusMul_isometry`, `logMetric_pullback_torusExp`, `localLogInverseBranch_exact_scaling` |
| `CalabiYauForm.lean` | `pullback_torusHolomorphicVolume`, `poincareResidueForm`, `towerCalabiYauForm_ne_zero`, `towerCalabiYauForm_pullback` |
| `FermatSlice.lean` | `fermatPatchPoint_reduced_eq`, `fermatQuintic_fermatPatchPoint` |

## Run and verify locally

Serve the static site:

```bash
python3 -m http.server 8000
```

Run the JavaScript math unit tests (Node 22+):

```bash
node --test tests/math.test.mjs
```

Verify the complete Lean 4 proof library:

```bash
cd formal
lake exe cache get
lake build
lake env lean SelfSimilarCY.lean
```

## Repository layout

```text
├── index.html               # Interactive 3D studio & proof ledger
├── assets/
│   ├── fonts/               # Vendored OFL fonts (Hayami Glass Lab)
│   └── vendor/three/        # Vendored Three.js
├── src/
│   ├── math/                # Complex, Laurent, Fermat, and pullback kernels
│   ├── visual/              # Three.js stage, SVG tower, and HGL runtime
│   ├── styles/              # HGL tokens, glass components, and studio layout
│   └── main.js              # Application controller
├── tests/
│   └── math.test.mjs        # Numerical invariant checks
└── formal/
    ├── SelfSimilarCY.lean   # Aggregate Lean 4 entry point
    └── SelfSimilarCY/       # 8 zero-sorry formal proof modules
```

## License

Apache License 2.0. See [LICENSE](LICENSE).
