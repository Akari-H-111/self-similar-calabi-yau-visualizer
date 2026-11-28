import assert from "node:assert/strict";
import test from "node:test";
import { abs, complex, coordinatePower, sub } from "../src/math/complex.js";
import { buildLaurentSlice, discriminant, evaluateLaurentW } from "../src/math/laurent.js";
import { buildFermatQuinticSlice } from "../src/math/fermat.js";
import { buildLocalPullbackPatch, torusPreimageFiber, towerInvariants } from "../src/math/pullback.js";

test("Laurent mirror slice satisfies W_kappa(z) = lambda to machine precision", () => {
  const slice = buildLaurentSlice({ kappa: 1, lambda: 6.2, thetaSegments: 32, phiSegments: 24 });
  assert.equal(slice.branches.length, 2);
  assert.ok(slice.validCount > 1500);
  assert.ok(slice.maxResidual < 1e-12, `Expected residual < 1e-12, got ${slice.maxResidual}`);
  assert.equal(slice.discriminant.isRegular, true);
});

test("Discriminant vanishes precisely at lambda^5 = 5^5 * kappa", () => {
  const crit = discriminant(1, 5);
  assert.equal(crit.isRegular, false);
  assert.ok(crit.magnitude < 1e-12);

  const reg = discriminant(1, 6.2);
  assert.equal(reg.isRegular, true);
  assert.ok(reg.magnitude > 1000);
});

test("Fermat quintic cross-section satisfies 1 + sum z_i^5 = 0 across all 25 patches", () => {
  const slice = buildFermatQuinticSlice({ thetaSegments: 14, xiSegments: 8 });
  assert.equal(slice.branches.length, 25);
  assert.ok(slice.maxResidual < 1e-12, `Expected residual < 1e-12, got ${slice.maxResidual}`);
});

test("Torus preimage fiber has exact cardinality D^4 and satisfies P_D(x) = y", () => {
  const y = [complex(1.2, 0.4), complex(-0.7, 0.9), complex(0.5, -1.1), complex(1.0, 0.2)];
  for (const D of [2, 3]) {
    const fiber = torusPreimageFiber(D, y);
    assert.equal(fiber.length, D ** 4);
    for (const pt of fiber) {
      const img = coordinatePower(D, pt.coordinates);
      for (let i = 0; i < 4; i++) {
        assert.ok(abs(sub(img[i], y[i])) < 1e-11);
      }
    }
  }
});

test("Local logarithmic pullback patch verifies P_D(z_child) = z_parent and exact 1/D scaling", () => {
  const laurent = buildLaurentSlice({ kappa: 1, lambda: 6.2, thetaSegments: 40, phiSegments: 32 });
  const patch = buildLocalPullbackPatch(laurent, {
    branch: 0,
    radius: 3,
    D: 3,
    rootMultiIndex: [1, 2, 0, 1],
  });
  assert.equal(patch.pointCount, 49);
  assert.ok(patch.maxPowerError < 1e-12);
  assert.ok(patch.maxInheritedResidual < 1e-11);
  assert.ok(patch.maxLogScaleError < 1e-12);

  const fermat = buildFermatQuinticSlice({ thetaSegments: 16, xiSegments: 10 });
  const fPatch = buildLocalPullbackPatch(fermat, {
    branch: 0,
    iCenter: 8,
    jCenter: 5,
    radius: 2,
    D: 2,
    rootMultiIndex: [1, 0, 1, 0],
  });
  assert.equal(fPatch.pointCount, 25);
  assert.ok(fPatch.maxPowerError < 1e-12);
  assert.ok(fPatch.maxInheritedResidual < 1e-11);
  assert.ok(fPatch.maxLogScaleError < 1e-12);
});

test("Tower invariants compute exact BigInt D^n, D^(4n), and D^(2n)", () => {
  const inv = towerInvariants(3, 4);
  assert.equal(inv.stepDegree, 81n);
  assert.equal(inv.totalExponent, 81n);
  assert.equal(inv.totalSheets, 43046721n);
  assert.equal(inv.metricScaleStep, 9n);
  assert.equal(inv.metricScaleTotal, 6561n);

  // Evaluate W_kappa directly at diagonal point (1,1,1,1) for kappa=1 -> 5
  const w = evaluateLaurentW([complex(1), complex(1), complex(1), complex(1)], 1);
  assert.ok(abs(sub(w, complex(5, 0))) < 1e-14);
});
