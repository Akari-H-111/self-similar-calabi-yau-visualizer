/**
 * Fermat Quintic Calabi–Yau Cross-Section (Hanson 1994):
 *   Z₀⁵ + Z₁⁵ + Z₂⁵ + Z₃⁵ + Z₄⁵ = 0, with Z₀ = 1, z₃ = z₄ = -1
 *   ⇒ z₁⁵ + z₂⁵ = 1, parametrized by 25 fifth-root phase patches (k₁, k₂) ∈ {0..4}².
 *
 * Formally verified in formal/SelfSimilarCY/FermatSlice.lean.
 */

import { abs, add, complex, mul, powFrac, powNat, rootOfUnity } from "./complex.js";

export function evaluateFermatQuintic(z) {
  let sum = complex(1, 0);
  for (let i = 0; i < 4; i++) {
    sum = add(sum, powNat(z[i], 5));
  }
  const magnitude = abs(sum);
  const scaleEst = Math.max(1, ...z.map((zi) => abs(zi) ** 5));
  return { value: sum, magnitude, scale: scaleEst };
}

/**
 * Generates all 25 phase-labelled patches of the Fermat quintic cross-section.
 * Projection into R³: (Re z₁, cos(α)·Re z₂ + sin(α)·Im z₂, Im z₁)
 * where α is the user-controllable 4D projection angle (default 0 → (Re z₁, Re z₂, Im z₁)).
 */
export function buildFermatQuinticSlice({
  thetaSegments = 20,
  xiSegments = 12,
  xiWindow = 1.15,
  projAngle = 0.0,
} = {}) {
  const cosA = Math.cos(projAngle);
  const sinA = Math.sin(projAngle);
  const branches = [];
  let maxResidual = 0;
  let validCount = 0;

  for (let k1 = 0; k1 < 5; k1++) {
    const rot1 = rootOfUnity(5, k1);
    for (let k2 = 0; k2 < 5; k2++) {
      const rot2 = rootOfUnity(5, k2);
      const branchIndex = k1 * 5 + k2;
      const positions = [];
      const phases = [];
      const residuals = [];
      const valid = [];
      const indices = [];
      const records = [];

      for (let i = 0; i <= thetaSegments; i++) {
        const theta = (i / thetaSegments) * (Math.PI / 2);
        const ct = Math.cos(theta);
        const st = Math.sin(theta);
        for (let j = 0; j <= xiSegments; j++) {
          const xi = -xiWindow + (2 * xiWindow * j) / xiSegments;
          const ch = Math.cosh(xi);
          const sh = Math.sinh(xi);

          // u₁ = cos(θ - iξ), u₂ = sin(θ - iξ)
          const u1 = complex(ct * ch, st * sh);
          const u2 = complex(st * ch, -ct * sh);

          const z1 = mul(rot1, powFrac(u1, 2 / 5));
          const z2 = mul(rot2, powFrac(u2, 2 / 5));
          const coords = [z1, z2, complex(-1, 0), complex(-1, 0)];
          const res = evaluateFermatQuintic(coords);
          const tol = 2e-10 * res.scale;
          const isValid = Number.isFinite(res.magnitude) && res.magnitude <= tol;

          const yProj = cosA * z2.re + sinA * z2.im;
          positions.push(z1.re, yProj, z1.im);
          phases.push(branchIndex / 24);
          residuals.push(res.magnitude);
          valid.push(isValid);
          records.push({
            id: `fermat-k${k1}-${k2}-${i}-${j}`,
            branch: branchIndex,
            k1,
            k2,
            i,
            j,
            theta,
            xi,
            coordinates: coords,
            residual: res.magnitude,
            tolerance: tol,
            valid: isValid,
          });
          if (isValid) {
            validCount++;
            if (res.magnitude > maxResidual) maxResidual = res.magnitude;
          }
        }
      }

      const row = xiSegments + 1;
      for (let i = 0; i < thetaSegments; i++) {
        for (let j = 0; j < xiSegments; j++) {
          const a = i * row + j;
          const b = a + row;
          const c = b + 1;
          const d = a + 1;
          if (valid[a] && valid[b] && valid[c]) indices.push(a, b, c);
          if (valid[a] && valid[c] && valid[d]) indices.push(a, c, d);
        }
      }

      branches.push({
        branchIndex,
        k1,
        k2,
        label: `phase (${k1}, ${k2})`,
        positions: new Float32Array(positions),
        phases: new Float32Array(phases),
        residuals: new Float64Array(residuals),
        valid,
        indices: new Uint32Array(indices),
        records,
      });
    }
  }

  return {
    kind: "fermat_quintic_slice",
    thetaSegments,
    phiSegments: xiSegments,
    xiWindow,
    projAngle,
    validCount,
    maxResidual,
    branches,
  };
}
