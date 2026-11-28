# Zenodo and ResearchGate Submission Guide

## Status: published 2026-11-28

- **Zenodo:** https://doi.org/10.5281/zenodo.24621337 (record 24621337, version 1.0, CC BY 4.0, preprint)
- **ResearchGate:** https://www.researchgate.net/publication/418469769 (preprint, public full text, CC BY 4.0, not peer reviewed)
- **Uploaded PDF:** `paper/self-similar-calabi-yau-tower.pdf`, 2,710,131 bytes, MD5 `4690da734ed983fca9d7f2eaa7afe02e`, SHA-256 `0799512d6959b48f520b636688e8033f806aa0725197088b6bf746f115c2329b`
- **Creators on both sites:** Akari Hayami; Jian-Yu Huang

## Primary file to upload

- **PDF manuscript (15 pages, A4, audited):** `paper/self-similar-calabi-yau-tower.pdf`
- **Optional cover image (800 × 420):** `assets/linkedin-featured.png`
- **Companion code & Lean 4 repository:** `https://github.com/Akari-H-111/self-similar-calabi-yau-visualizer`
- **Live 3D interactive studio:** `https://akari-h-111.github.io/self-similar-calabi-yau-visualizer/`

## Title

Self-Similar Calabi–Yau Pullback Towers on the Complex Four-Torus: Complete Lean 4 Formalization and Multi-View Geometry

## Authors

Akari Hayami; Jian-Yu Huang (the PDF title page reads "Akari Hayami (Jian-Yu Huang)", Hayami Glass Lab · Independent Mathematical Research)

## Abstract (ready to paste)

We study the pullback tower $X_n = (P_D^n)^{-1}(X_0)$ on the four-dimensional complex algebraic torus $T = (\mathbb{C}^\times)^4$. The base fiber $X_0 = W_\kappa^{-1}(\lambda)$ comes from the Laurent superpotential $W_\kappa(z) = \sum_{i=1}^4 z_i + \kappa \prod_{i=1}^4 z_i^{-1}$ of the mirror Landau–Ginzburg model. For a positive integer $D \ge 1$, the map $P_D(z_1,\dots,z_4) = (z_1^D,\dots,z_4^D)$ raises each coordinate to the $D$-th power, giving a non-trivial tower when $D \ge 2$.

We present a complete Lean 4 formalization across eight modules, with zero `sorry` and zero `axiom`. In the regular regime $\kappa = 0$ or $\lambda^5 \neq 5^5 \kappa$, we prove four structural theorems across the entire tower. First, every level $X_n$ is regular, with a surjective total complex Fréchet differential $df_{D^n}|_z$, tangent dimension $\dim_{\mathbb{C}} T_z X_n = 3$, and local implicit charts of codimension $1$. Second, every step $q_n : X_{n+1} \to X_n$ is a surjective topological covering map (`IsCoveringMap`) with finite fibers of exact cardinality $D^4$, giving $D^{4n}$ sheets over $X_0$. The finite kernel $\ker(P_D) \cong (\mu_D)^4$ preserves every level and acts simply transitively on each fiber. Third, the canonical logarithmic Hermitian metric $g_{\log}$ is invariant under every torus translation and satisfies $P_D^* g_{\log} = D^2 g_{\log}$ for all $D \in \mathbb{N}$. Under $\exp_4 : \mathbb{C}^4 \to T$, $g_{\log}$ pulls back to the flat Euclidean metric, so local inverse branches scale displacements by $1/D$. Fourth, the Poincaré residue of $\Omega_T = \bigwedge_{i=1}^4 dz_i/z_i$ defines a canonical, nonvanishing complex-alternating $3$-form $\omega_{X_n,z}$ on every tangent space $T_z X_n$. This $3$-form does not depend on the choice of normal vector, and it pulls back by $P_D^* \omega_{X_n} = D^4 \omega_{X_{n+1}}$.

We pair these machine-checked proofs with an open-source 3D studio that runs in a web browser. The studio renders the quadratic lift of the Laurent fiber, Hanson's $25$-patch cross-section of the Fermat quintic (also verified algebraically in Lean 4), and a local $1/D$ microscope in logarithmic coordinates. Numerical residuals stay below $10^{-14}$ on base slices and logarithmic scaling checks, and at most $3.12 \times 10^{-14}$ on $D = 3$ checks of the pullback hypersurface.

## Keywords

Calabi–Yau threefold, Mirror symmetry, Landau–Ginzburg superpotential, Covering spaces, Logarithmic metric, Poincaré residue, Lean 4, Formal verification, Mathematical visualization

## License

- Manuscript PDF: `CC-BY-4.0`
- Code & Lean 4 formalization: `Apache-2.0`

## Verification summary

- **Lean 4:** `leanprover/lean4:v4.34.0`, Mathlib `7801e8406155c31b340d28e2762f754d02b5e9b0`, 8 modules, `8933` jobs, `0 sorry`, `0 axiom`, `0 admit`.
- **Numerical tests:** `node --test tests/math.test.mjs` (6/6 passing).
- **Independent audit:** Audited by a fresh `gemini-4-hydrogen-referee@agy` session on `math-forum` (`review #1`, `#2`); `0` undefined references, `0` undefined citations, `0` errors.
