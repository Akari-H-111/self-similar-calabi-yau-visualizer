/**
 * Exact complex arithmetic and 4D torus utilities.
 * Pure ES module with zero DOM or WebGL dependencies.
 */

export const complex = (re, im = 0) => ({ re, im });

export const add = (a, b) => ({ re: a.re + b.re, im: a.im + b.im });
export const sub = (a, b) => ({ re: a.re - b.re, im: a.im - b.im });
export const mul = (a, b) => ({
  re: a.re * b.re - a.im * b.im,
  im: a.re * b.im + a.im * b.re,
});
export const scale = (a, s) => ({ re: a.re * s, im: a.im * s });
export const abs = (a) => Math.hypot(a.re, a.im);
export const arg = (a) => Math.atan2(a.im, a.re);

export const div = (a, b) => {
  const denom = b.re * b.re + b.im * b.im;
  if (denom === 0 || !Number.isFinite(denom)) {
    throw new RangeError("Complex division by zero.");
  }
  return {
    re: (a.re * b.re + a.im * b.im) / denom,
    im: (a.im * b.re - a.re * b.im) / denom,
  };
};

export const powNat = (z, n) => {
  let result = { re: 1, im: 0 };
  let base = { re: z.re, im: z.im };
  let k = n;
  while (k > 0) {
    if (k & 1) result = mul(result, base);
    k >>= 1;
    if (k > 0) base = mul(base, base);
  }
  return result;
};

export const sqrtPrincipal = (z) => {
  if (z.im === 0) {
    return z.re >= 0
      ? { re: Math.sqrt(z.re), im: 0 }
      : { re: 0, im: Math.sqrt(-z.re) };
  }
  const r = Math.hypot(z.re, z.im);
  const re = Math.sqrt(Math.max(0, (r + z.re) * 0.5));
  const im = Math.sqrt(Math.max(0, (r - z.re) * 0.5));
  return { re, im: z.im < 0 ? -im : im };
};

export const powFrac = (z, exp) => {
  const r = Math.hypot(z.re, z.im);
  if (r === 0) return { re: 0, im: 0 };
  const theta = Math.atan2(z.im, z.re);
  const m = r ** exp;
  return { re: m * Math.cos(theta * exp), im: m * Math.sin(theta * exp) };
};

export const expComplex = (w) => {
  const m = Math.exp(w.re);
  return { re: m * Math.cos(w.im), im: m * Math.sin(w.im) };
};

export const rootOfUnity = (D, k) => {
  const angle = (2 * Math.PI * k) / D;
  return { re: Math.cos(angle), im: Math.sin(angle) };
};

export const unwrapNear = (angle, ref) =>
  angle + Math.round((ref - angle) / (2 * Math.PI)) * 2 * Math.PI;

export const coordinatePower = (D, z) => z.map((zi) => powNat(zi, D));

export const logCoordinates = (z, refAngles) =>
  z.map((zi, i) => ({
    re: Math.log(abs(zi)),
    im: unwrapNear(arg(zi), refAngles[i]),
  }));

export const expCoordinates = (logs) => logs.map(expComplex);
