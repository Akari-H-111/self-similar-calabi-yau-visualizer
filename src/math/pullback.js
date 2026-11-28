/**
 * Coordinate-power pullback engine P_D(z) = (z₁^D, z₂^D, z₃^D, z₄^D):
 * - Exact local logarithmic inverse-branch patch X₁ → X₀ with 1/D contraction
 * - Exact D⁴ deck-orbit generator (μ_D)⁴
 * - Tower invariant metrics: exponent D^n, sheets D^(4n), metric scale D^(2n)
 *
 * Formally verified in formal/SelfSimilarCY/{LogMetric,CoveringDeck,TowerRegularity}.lean.
 */

import {
  abs,
  arg,
  coordinatePower,
  expCoordinates,
  logCoordinates,
  mul,
  rootOfUnity,
  sub,
} from "./complex.js";
import { evaluateFermatQuintic } from "./fermat.js";
import { laurentResidual } from "./laurent.js";

/**
 * Computes exact tower invariants at depth n for coordinate exponent D.
 * Uses BigInt for exact large-depth counts without floating-point overflow.
 */
export function towerInvariants(D, depth) {
  const bD = BigInt(D);
  const bN = BigInt(depth);
  const stepDegree = bD ** 4n;
  const totalExponent = bD ** bN;
  const totalSheets = stepDegree ** bN;
  const metricScaleStep = bD ** 2n;
  const metricScaleTotal = metricScaleStep ** bN;
  return {
    D,
    depth,
    stepDegree,
    totalExponent,
    totalSheets,
    metricScaleStep,
    metricScaleTotal,
  };
}

/**
 * Generates the exact D⁴ preimage fiber P_D⁻¹(y) of a torus point y ∈ (C*)⁴
 * as a deck orbit of the principal D-th root under (μ_D)⁴.
 */
export function torusPreimageFiber(D, y) {
  const baseAngles = y.map(arg);
  const baseLogs = logCoordinates(y, baseAngles);
  const principalRoot = expCoordinates(
    baseLogs.map((w) => ({ re: w.re / D, im: w.im / D }))
  );
  const fiber = [];
  for (let k0 = 0; k0 < D; k0++) {
    const r0 = rootOfUnity(D, k0);
    for (let k1 = 0; k1 < D; k1++) {
      const r1 = rootOfUnity(D, k1);
      for (let k2 = 0; k2 < D; k2++) {
        const r2 = rootOfUnity(D, k2);
        for (let k3 = 0; k3 < D; k3++) {
          const r3 = rootOfUnity(D, k3);
          const pt = [
            mul(r0, principalRoot[0]),
            mul(r1, principalRoot[1]),
            mul(r2, principalRoot[2]),
            mul(r3, principalRoot[3]),
          ];
          fiber.push({ rootMultiIndex: [k0, k1, k2, k3], coordinates: pt });
        }
      }
    }
  }
  return fiber;
}

/**
 * Computes a verified local inverse-branch comparison patch (X₁ vs X₀)
 * in normalized logarithmic coordinates around a chosen interior vertex.
 *
 * Under the universal cover w = log z:
 *   w_child = (w_parent + 2πi k) / D
 * so D · (w_child - w_child,0) = (w_parent - w_parent,0) identically.
 */
export function buildLocalPullbackPatch(
  slice,
  {
    branch = 0,
    iCenter,
    jCenter,
    radius = 4,
    D = 2,
    rootMultiIndex = [0, 0, 0, 0],
  } = {}
) {
  const br = slice.branches[branch];
  if (!br) throw new RangeError("Invalid branch index.");

  const row = slice.phiSegments + 1;
  const ci = iCenter ?? Math.floor(slice.thetaSegments * 0.5);
  const cj = jCenter ?? Math.floor(slice.phiSegments * 0.5);

  const safeI = Math.max(radius, Math.min(slice.thetaSegments - radius, ci));
  const safeJ = Math.max(radius, Math.min(slice.phiSegments - radius, cj));
  const centerIdx = safeI * row + safeJ;
  const seed = br.records[centerIdx];

  if (!seed || !seed.valid || seed.coordinates.some((z) => abs(z) <= 1e-10)) {
    throw new RangeError("Center vertex is outside the nonzero torus chart.");
  }

  const side = radius * 2 + 1;
  const centerAngles = seed.coordinates.map(arg);
  const centerLogs = logCoordinates(seed.coordinates, centerAngles);
  const childCenterLogs = centerLogs.map((w, idx) => ({
    re: w.re / D,
    im: (w.im + 2 * Math.PI * rootMultiIndex[idx]) / D,
  }));

  const isFermat = slice.kind === "fermat_quintic_slice";
  const parentPositions = [];
  const childPositions = [];
  const childRawPositions = [];
  const phases = [];
  const indices = [];

  let maxPowerError = 0;
  let maxInheritedResidual = 0;
  let maxLogScaleError = 0;

  for (let di = -radius; di <= radius; di++) {
    for (let dj = -radius; dj <= radius; dj++) {
      const idx = (safeI + di) * row + (safeJ + dj);
      const rec = br.records[idx];
      if (!rec || !rec.valid || rec.coordinates.some((z) => abs(z) <= 1e-10)) {
        throw new RangeError("Patch crosses a zero coordinate or invalid sample.");
      }

      const pLogs = logCoordinates(rec.coordinates, centerAngles);
      const cLogs = pLogs.map((w, c) => ({
        re: w.re / D,
        im: (w.im + 2 * Math.PI * rootMultiIndex[c]) / D,
      }));
      const cCoords = expCoordinates(cLogs);

      // Verify exact P_D(z_child) = z_parent
      const powered = coordinatePower(D, cCoords);
      for (let c = 0; c < 4; c++) {
        const err = abs(sub(powered[c], rec.coordinates[c]));
        if (err > maxPowerError) maxPowerError = err;
        const scaleErr = Math.max(
          Math.abs(D * (cLogs[c].re - childCenterLogs[c].re) - (pLogs[c].re - centerLogs[c].re)),
          Math.abs(D * (cLogs[c].im - childCenterLogs[c].im) - (pLogs[c].im - centerLogs[c].im))
        );
        if (scaleErr > maxLogScaleError) maxLogScaleError = scaleErr;
      }

      // Verify inherited hypersurface membership f_D(z_child) = 0
      const resMag = isFermat
        ? evaluateFermatQuintic(powered).magnitude
        : laurentResidual(powered, slice.kappa, slice.lambda).magnitude;
      if (resMag > maxInheritedResidual) maxInheritedResidual = resMag;

      // Normalized local log-chart 3D display coordinates.
      // For Laurent slices, |z₁| and |z₂| are constant along S¹×S¹, so we use
      // the non-degenerate 3D coordinates (Δarg z₁, 2.2·ΔRe w₄ + 1.4·ΔIm w₄, Δarg z₂).
      const px = isFermat ? pLogs[0].re - centerLogs[0].re : pLogs[0].im - centerLogs[0].im;
      const py = isFermat
        ? pLogs[1].re - centerLogs[1].re
        : 2.2 * (pLogs[3].re - centerLogs[3].re) + 1.4 * (pLogs[3].im - centerLogs[3].im);
      const pz = isFermat ? pLogs[0].im - centerLogs[0].im : pLogs[1].im - centerLogs[1].im;

      const cx = D * (isFermat ? cLogs[0].re - childCenterLogs[0].re : cLogs[0].im - childCenterLogs[0].im);
      const cy = D * (isFermat
        ? cLogs[1].re - childCenterLogs[1].re
        : 2.2 * (cLogs[3].re - childCenterLogs[3].re) + 1.4 * (cLogs[3].im - childCenterLogs[3].im));
      const cz = D * (isFermat ? cLogs[0].im - childCenterLogs[0].im : cLogs[1].im - childCenterLogs[1].im);

      parentPositions.push(px, py, pz);
      childPositions.push(cx, cy, cz);
      childRawPositions.push(cCoords[0].re, isFermat ? cCoords[1].re : cCoords[3].re * 0.42, cCoords[0].im);
      phases.push(((di + radius) / (side - 1) + (dj + radius) / (side - 1)) * 0.5);
    }
  }

  for (let i = 0; i < side - 1; i++) {
    for (let j = 0; j < side - 1; j++) {
      const a = i * side + j;
      const b = a + side;
      const c = b + 1;
      const d = a + 1;
      indices.push(a, b, c, a, c, d);
    }
  }

  return {
    kind: "local_pullback_patch",
    D,
    rootMultiIndex: [...rootMultiIndex],
    branch,
    centerId: seed.id,
    centerCoordinates: seed.coordinates,
    side,
    pointCount: side * side,
    parentPositions: new Float32Array(parentPositions),
    childPositions: new Float32Array(childPositions),
    childRawPositions: new Float32Array(childRawPositions),
    phases: new Float32Array(phases),
    indices: new Uint32Array(indices),
    maxPowerError,
    maxInheritedResidual,
    maxLogScaleError,
  };
}
