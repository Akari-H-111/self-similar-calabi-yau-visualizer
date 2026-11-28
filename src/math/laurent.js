/**
 * Mirror Landau–Ginzburg Laurent superpotential on T = (C*)^4:
 *   W_κ(z) = z₁ + z₂ + z₃ + z₄ + κ / (z₁ z₂ z₃ z₄) = λ
 *
 * Includes exact discriminant distance Δ = λ⁵ - 5⁵ κ,
 * two-branch quadratic lift slice over S¹ × S¹, and residual audit.
 */

import { abs, add, arg, complex, div, mul, powNat, scale, sqrtPrincipal, sub } from "./complex.js";

export function evaluateLaurentW(z, kappa) {
  const k = typeof kappa === "number" ? complex(kappa, 0) : kappa;
  let sum = complex(0, 0);
  let prod = complex(1, 0);
  for (let i = 0; i < 4; i++) {
    sum = add(sum, z[i]);
    prod = mul(prod, z[i]);
  }
  const recip = div(k, prod);
  return add(sum, recip);
}

export function laurentResidual(z, kappa, lambda) {
  const lam = typeof lambda === "number" ? complex(lambda, 0) : lambda;
  const val = evaluateLaurentW(z, kappa);
  const diff = sub(val, lam);
  const mag = abs(diff);
  const scaleEst = Math.max(1, abs(lam), ...z.map(abs));
  return { value: val, residual: diff, magnitude: mag, scale: scaleEst };
}

/**
 * Exact discriminant Δ = λ⁵ - 3125 κ.
 * Theorem (CriticalLocus.lean): for κ ≠ 0, X₀ = W_κ⁻¹(λ) is singular iff Δ = 0.
 */
export function discriminant(kappa, lambda) {
  const k = typeof kappa === "number" ? complex(kappa, 0) : kappa;
  const l = typeof lambda === "number" ? complex(lambda, 0) : lambda;
  const l5 = powNat(l, 5);
  const term = scale(k, 3125);
  const delta = sub(l5, term);
  const magnitude = abs(delta);
  const scaleNorm = Math.max(1, abs(l5), abs(term));
  return {
    delta,
    magnitude,
    normalized: magnitude / scaleNorm,
    isRegular: abs(k) === 0 || magnitude > 1e-10 * scaleNorm,
    criticalLambdaRadius: abs(k) === 0 ? 0 : 5 * Math.pow(abs(k), 0.2),
  };
}

/**
 * Quadratic lift roots for z₄ given z₁, z₂, z₃ ∈ C*:
 *   z₄² - (λ - z₁ - z₂ - z₃) z₄ + κ / (z₁ z₂ z₃) = 0
 * Theorem (Superpotential.lean): quadraticLift_iff_mem_baseFiber.
 */
export function solveQuadraticLift(z1, z2, z3, kappa, lambda) {
  const k = typeof kappa === "number" ? complex(kappa, 0) : kappa;
  const l = typeof lambda === "number" ? complex(lambda, 0) : lambda;
  const mu = sub(sub(sub(l, z1), z2), z3);
  const c = div(k, mul(mul(z1, z2), z3));
  const disc = sub(mul(mu, mu), scale(c, 4));
  const root = sqrtPrincipal(disc);
  // Cancellation-free complex quadratic formula (Vieta's relation r0 * r1 = c)
  const dot = mu.re * root.re + mu.im * root.im;
  const polish = (z) => {
    const f = add(sub(mul(z, z), mul(mu, z)), c);
    const df = sub(scale(z, 2), mu);
    return abs(df) > 1e-12 ? sub(z, div(f, df)) : z;
  };
  const rBig = polish(scale(dot >= 0 ? add(mu, root) : sub(mu, root), 0.5));
  const rSmall = polish(abs(rBig) > 1e-15 ? div(c, rBig) : scale(sub(mu, root), 0.5));
  return rBig.re < rSmall.re || (rBig.re === rSmall.re && rBig.im <= rSmall.im)
    ? [rBig, rSmall]
    : [rSmall, rBig];
}

/**
 * Builds the exact two-branch S¹ × S¹ parameter slice of X₀ = W_κ⁻¹(λ)
 * with z₁ = r₁ e^{iθ}, z₂ = r₂ e^{iφ}, z₃ = c₃, and z₄ solving the quadratic lift.
 * Projected to 3D via (Re z₁, Im z₁, Re z₄) or custom projection.
 */
export function buildLaurentSlice({
  kappa = 1,
  lambda = 6.2,
  r1 = 1.0,
  r2 = 1.0,
  c3 = complex(1, 0),
  thetaSegments = 96,
  phiSegments = 64,
} = {}) {
  const branches = [0, 1].map((branchIndex) => ({
    branchIndex,
    positions: [],
    phases: [],
    residuals: [],
    valid: [],
    indices: [],
    records: [],
  }));

  let maxResidual = 0;
  let validCount = 0;

  for (let i = 0; i <= thetaSegments; i++) {
    const theta = (i / thetaSegments) * Math.PI * 2;
    const z1 = complex(r1 * Math.cos(theta), r1 * Math.sin(theta));
    for (let j = 0; j <= phiSegments; j++) {
      const phi = (j / phiSegments) * Math.PI * 2;
      const z2 = complex(r2 * Math.cos(phi), r2 * Math.sin(phi));
      const roots = solveQuadraticLift(z1, z2, c3, kappa, lambda);

      for (let b = 0; b < 2; b++) {
        const z4 = roots[b];
        const coords = [z1, z2, c3, z4];
        const res = laurentResidual(coords, kappa, lambda);
        const isValid = abs(z4) > 1e-10 && Number.isFinite(res.magnitude);
        const br = branches[b];

        // 3D display coordinates: non-degenerate linear projection of (z₁, z₂, z₄)
        // unfolding both S¹ angles (θ, φ) cleanly without flat-ribbon self-overlap.
        const px = z1.re + 0.38 * z2.re;
        const py = 0.48 * z4.re + 0.28 * z4.im;
        const pz = z1.im + 0.38 * z2.im;
        br.positions.push(px, py, pz);
        const ph = (arg(z4) + Math.PI) / (2 * Math.PI);
        br.phases.push(ph);
        br.residuals.push(res.magnitude);
        br.valid.push(isValid);
        br.records.push({
          id: `laurent-b${b}-${i}-${j}`,
          branch: b,
          i,
          j,
          theta,
          phi,
          coordinates: coords,
          residual: res.magnitude,
          tolerance: 1e-10 * res.scale,
          valid: isValid,
        });
        if (isValid) {
          validCount++;
          if (res.magnitude > maxResidual) maxResidual = res.magnitude;
        }
      }
    }
  }

  const row = phiSegments + 1;
  for (const br of branches) {
    for (let i = 0; i < thetaSegments; i++) {
      for (let j = 0; j < phiSegments; j++) {
        const a = i * row + j;
        const b = a + row;
        const c = b + 1;
        const d = a + 1;
        if (br.valid[a] && br.valid[b] && br.valid[c]) br.indices.push(a, b, c);
        if (br.valid[a] && br.valid[c] && br.valid[d]) br.indices.push(a, c, d);
      }
    }
  }

  return {
    kind: "laurent_mirror_slice",
    kappa,
    lambda,
    r1,
    r2,
    c3,
    thetaSegments,
    phiSegments,
    validCount,
    maxResidual,
    discriminant: discriminant(kappa, lambda),
    branches: branches.map((br) => ({
      branchIndex: br.branchIndex,
      positions: new Float32Array(br.positions),
      phases: new Float32Array(br.phases),
      residuals: new Float64Array(br.residuals),
      valid: br.valid,
      indices: new Uint32Array(br.indices),
      records: br.records,
    })),
  };
}
