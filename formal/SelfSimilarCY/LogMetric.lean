import SelfSimilarCY.TowerRegularity
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv

/-!
# Logarithmic Metric Self-Similarity and Exponential Linearization

This module formalizes the exact metric self-similarity of the coordinate-power
pullback tower on the complex torus `T = (ℂˣ)⁴`:

1. `logMetric z u v = ∑ᵢ conj(uᵢ) vᵢ / |zᵢ|²` (Hermitian logarithmic metric)
   and `logNormSq z v = ∑ᵢ ‖vᵢ‖² / ‖zᵢ‖²` (Riemannian squared norm).
2. **Exact Metric Pullback Scaling (`P_D* g_log = D² g_log`)**:
   for every `D : ℕ`, `z ∈ T`, and `u, v ∈ ℂ⁴`,
   `g_log(P_D(z))(dP_D|_z u, dP_D|_z v) = D² · g_log(z)(u, v)`.
3. **Iterated Scaling**: `((P_D^n)* g_log) = D^(2n) · g_log`.
4. **Torus & Deck-Group Isometry**: multiplication by any `a ∈ T` (and in
   particular every deck transformation `g ∈ ker(P_D)`) is an exact isometry
   of `g_log`.
5. **Exponential Universal Cover & Exact `1/D` Local Contraction**:
   `exp₄ : ℂ⁴ → T` satisfies `P_D(exp₄ w) = exp₄(D · w)`, pulls `g_log` back
   to the flat Euclidean metric on `ℂ⁴`, and its local inverse branches
   `w ↦ (w + 2πi k) / D` contract tangent displacements by exact factor `1/D`.
-/

namespace SelfSimilarCY

open scoped BigOperators

/-- Canonical torus-invariant Hermitian logarithmic metric on `T = (ℂˣ)⁴`. -/
noncomputable def logMetric (z : Torus4) (u v : Point4) : ℂ :=
  ∑ i : Fin 4, star (u i) * v i / ((z i : ℂ) * star (z i : ℂ))

/-- Canonical Riemannian logarithmic squared norm `‖v‖²_{g_log, z} = ∑ᵢ ‖vᵢ‖² / ‖zᵢ‖²`. -/
noncomputable def logNormSq (z : Torus4) (v : Point4) : ℝ :=
  ∑ i : Fin 4, ‖v i‖ ^ 2 / ‖(z i : ℂ)‖ ^ 2

/-- Flat Euclidean Hermitian inner product on `ℂ⁴`. -/
def euclideanMetric (u v : Point4) : ℂ :=
  ∑ i : Fin 4, star (u i) * v i

/-- Flat Euclidean squared norm on `ℂ⁴`. -/
noncomputable def euclideanNormSq (v : Point4) : ℝ :=
  ∑ i : Fin 4, ‖v i‖ ^ 2

/-- Pullback of `logMetric` by `P_D` at `z ∈ T`. -/
noncomputable def pullbackLogMetric (D : ℕ) (z : Torus4) (u v : Point4) : ℂ :=
  logMetric (torusCoordinatePower D z)
    (coordinatePowerDifferential D z.toPoint4 u)
    (coordinatePowerDifferential D z.toPoint4 v)

/-- Pullback of `logNormSq` by `P_D` at `z ∈ T`. -/
noncomputable def pullbackLogNormSq (D : ℕ) (z : Torus4) (v : Point4) : ℝ :=
  logNormSq (torusCoordinatePower D z)
    (coordinatePowerDifferential D z.toPoint4 v)

/--
Exact Hermitian Metric Self-Similarity Theorem: `P_D* g_log = D² · g_log`.
Valid for every `D : ℕ`, every torus point `z ∈ T`, and all tangent vectors `u, v ∈ ℂ⁴`.
-/
theorem pullbackLogMetric_eq_sq_mul (D : ℕ) (z : Torus4) (u v : Point4) :
    pullbackLogMetric D z u v = (D : ℂ) ^ 2 * logMetric z u v := by
  unfold pullbackLogMetric logMetric
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  cases D with
  | zero =>
    simp [coordinatePowerDifferential_apply]
  | succ k =>
    have hzi : (z i : ℂ) ≠ 0 := (z i).ne_zero
    have hszi : star (z i : ℂ) ≠ 0 := star_ne_zero.mpr hzi
    have hpow : (z i : ℂ) ^ k ≠ 0 := pow_ne_zero k hzi
    have hspow : star ((z i : ℂ) ^ k) ≠ 0 := star_ne_zero.mpr hpow
    simp only [torusCoordinatePower_apply, Units.val_pow_eq_pow_val,
      coordinatePowerDifferential_apply, Torus4.toPoint4_apply, Nat.add_sub_cancel]
    rw [star_mul, star_mul, Complex.star_def, Complex.conj_natCast, ← Complex.star_def,
      pow_succ, star_mul]
    field_simp [hzi, hszi, hpow, hspow]

/--
Exact Riemannian Metric Self-Similarity Theorem: `‖dP_D|_z v‖²_{g_log} = D² · ‖v‖²_{g_log}`.
-/
theorem pullbackLogNormSq_eq_sq_mul (D : ℕ) (z : Torus4) (v : Point4) :
    pullbackLogNormSq D z v = (D : ℝ) ^ 2 * logNormSq z v := by
  unfold pullbackLogNormSq logNormSq
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  cases D with
  | zero =>
    simp [coordinatePowerDifferential_apply]
  | succ k =>
    have hzi : ‖(z i : ℂ)‖ ≠ 0 := norm_ne_zero_iff.mpr (z i).ne_zero
    simp only [torusCoordinatePower_apply, Units.val_pow_eq_pow_val,
      coordinatePowerDifferential_apply, Torus4.toPoint4_apply, Nat.add_sub_cancel,
      norm_mul, norm_pow, Complex.norm_natCast]
    rw [pow_succ]
    field_simp [hzi]
    ring

/-- Iterated `n`-step metric scaling: `(P_D^n)* g_log = D^(2n) · g_log`. -/
theorem pullbackLogMetric_iterate (D n : ℕ) (z : Torus4) (u v : Point4) :
    pullbackLogMetric (D ^ n) z u v = ((D : ℂ) ^ 2) ^ n * logMetric z u v := by
  rw [pullbackLogMetric_eq_sq_mul]
  push_cast
  rw [← pow_mul, mul_comm n 2, pow_mul]

/-- Iterated `n`-step Riemannian squared-norm scaling: `‖d(P_D^n)|_z v‖²_{g_log} = (D²)^n · ‖v‖²_{g_log}`. -/
theorem pullbackLogNormSq_iterate (D n : ℕ) (z : Torus4) (v : Point4) :
    pullbackLogNormSq (D ^ n) z v = ((D : ℝ) ^ 2) ^ n * logNormSq z v := by
  rw [pullbackLogNormSq_eq_sq_mul]
  push_cast
  rw [← pow_mul, mul_comm n 2, pow_mul]

/-- Differential of left torus multiplication `z ↦ a * z` on `ℂ⁴`. -/
noncomputable def torusMulDifferential (a : Torus4) : Point4 →L[ℂ] Point4 :=
  ContinuousLinearMap.pi fun i =>
    (a i : ℂ) • ContinuousLinearMap.proj (R := ℂ) i

@[simp]
theorem torusMulDifferential_apply (a : Torus4) (v : Point4) (i : Fin 4) :
    torusMulDifferential a v i = (a i : ℂ) * v i := by
  simp [torusMulDifferential, smul_eq_mul]

/-- Every torus translation `z ↦ a * z` (including every deck transformation in `ker(P_D)`)
is an exact isometry of `logMetric`. -/
theorem logMetric_torusMul_isometry (a z : Torus4) (u v : Point4) :
    logMetric (a * z) (torusMulDifferential a u) (torusMulDifferential a v) =
      logMetric z u v := by
  unfold logMetric
  apply Finset.sum_congr rfl
  intro i _
  have hai : (a i : ℂ) ≠ 0 := (a i).ne_zero
  have hsai : star (a i : ℂ) ≠ 0 := star_ne_zero.mpr hai
  have hzi : (z i : ℂ) ≠ 0 := (z i).ne_zero
  have hszi : star (z i : ℂ) ≠ 0 := star_ne_zero.mpr hzi
  simp only [Pi.mul_apply, Units.val_mul, torusMulDifferential_apply, star_mul]
  field_simp [hai, hsai, hzi, hszi]

theorem logNormSq_torusMul_isometry (a z : Torus4) (v : Point4) :
    logNormSq (a * z) (torusMulDifferential a v) = logNormSq z v := by
  unfold logNormSq
  apply Finset.sum_congr rfl
  intro i _
  have hai : ‖(a i : ℂ)‖ ≠ 0 := norm_ne_zero_iff.mpr (a i).ne_zero
  simp only [Pi.mul_apply, Units.val_mul, torusMulDifferential_apply, norm_mul]
  field_simp [hai]

/-- Exponential universal cover `exp₄ : ℂ⁴ → T`, `w ↦ (e^{w₁}, e^{w₂}, e^{w₃}, e^{w₄})`. -/
noncomputable def torusExp (w : Point4) : Torus4 :=
  fun i => Units.mk0 (Complex.exp (w i)) (Complex.exp_ne_zero (w i))

@[simp]
theorem torusExp_apply (w : Point4) (i : Fin 4) :
    (torusExp w i : ℂ) = Complex.exp (w i) := rfl

/-- Ambient exponential map `ℂ⁴ → ℂ⁴`. -/
noncomputable def torusExpPoint (w : Point4) : Point4 :=
  fun i => Complex.exp (w i)

@[simp]
theorem torusExp_toPoint4 (w : Point4) :
    (torusExp w).toPoint4 = torusExpPoint w := rfl

/-- Differential of `torusExpPoint` at `w : ℂ⁴`: `(d exp₄|_w v)ᵢ = e^{wᵢ} · vᵢ`. -/
noncomputable def torusExpDifferential (w : Point4) : Point4 →L[ℂ] Point4 :=
  ContinuousLinearMap.pi fun i =>
    Complex.exp (w i) • ContinuousLinearMap.proj (R := ℂ) i

@[simp]
theorem torusExpDifferential_apply (w v : Point4) (i : Fin 4) :
    torusExpDifferential w v i = Complex.exp (w i) * v i := by
  simp [torusExpDifferential, smul_eq_mul]

theorem torusExpPoint_hasStrictFDerivAt (w : Point4) :
    HasStrictFDerivAt torusExpPoint (torusExpDifferential w) w := by
  unfold torusExpPoint torusExpDifferential
  rw [hasStrictFDerivAt_pi]
  intro i
  have hproj : HasStrictFDerivAt (fun x : Point4 => x i)
      (ContinuousLinearMap.proj (R := ℂ) i) w :=
    (ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i).hasStrictFDerivAt
  have hexp : HasStrictDerivAt Complex.exp (Complex.exp (w i)) (w i) := by
    have hcd : ContDiffAt ℂ 1 Complex.exp (w i) := Complex.contDiff_exp.contDiffAt
    simpa [Complex.deriv_exp] using hcd.hasStrictDerivAt (by simp)
  simpa [Function.comp_def, smul_eq_mul] using
    hexp.comp_hasStrictFDerivAt w hproj

/-- Exponential linearization of `P_D`: `P_D(exp₄(w)) = exp₄(D · w)`. -/
theorem torusCoordinatePower_torusExp (D : ℕ) (w : Point4) :
    torusCoordinatePower D (torusExp w) = torusExp (fun i => (D : ℂ) * w i) := by
  funext i
  apply Units.ext
  simp [torusCoordinatePower_apply, torusExp_apply, Complex.exp_nat_mul]

/-- `exp₄` pulls back `g_log` to the exact flat Euclidean Hermitian metric on `ℂ⁴`. -/
theorem logMetric_pullback_torusExp (w u v : Point4) :
    logMetric (torusExp w) (torusExpDifferential w u) (torusExpDifferential w v) =
      euclideanMetric u v := by
  unfold logMetric euclideanMetric
  apply Finset.sum_congr rfl
  intro i _
  have he : Complex.exp (w i) ≠ 0 := Complex.exp_ne_zero (w i)
  have hse : star (Complex.exp (w i)) ≠ 0 := star_ne_zero.mpr he
  simp only [torusExp_apply, torusExpDifferential_apply, star_mul]
  field_simp [he, hse]

theorem logNormSq_pullback_torusExp (w v : Point4) :
    logNormSq (torusExp w) (torusExpDifferential w v) = euclideanNormSq v := by
  unfold logNormSq euclideanNormSq
  apply Finset.sum_congr rfl
  intro i _
  have he : ‖Complex.exp (w i)‖ ≠ 0 := norm_ne_zero_iff.mpr (Complex.exp_ne_zero (w i))
  simp only [torusExp_apply, torusExpDifferential_apply, norm_mul]
  field_simp [he]

/-- Local logarithmic inverse branch with root multi-index `k : Fin 4 → ℤ`:
`w'ᵢ = (wᵢ + 2πi kᵢ) / D`. -/
noncomputable def localLogInverseBranch (D : ℕ) (k : Fin 4 → ℤ) (w : Point4) : Point4 :=
  fun i => (w i + (k i : ℂ) * (2 * Real.pi * Complex.I)) / (D : ℂ)

/-- Every local logarithmic inverse branch maps under `P_D ∘ exp₄` back to `exp₄(w)`. -/
theorem torusCoordinatePower_torusExp_localLogInverseBranch
    {D : ℕ} (hD : 0 < D) (k : Fin 4 → ℤ) (w : Point4) :
    torusCoordinatePower D (torusExp (localLogInverseBranch D k w)) = torusExp w := by
  rw [torusCoordinatePower_torusExp]
  funext i
  apply Units.ext
  have hD0 : (D : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD)
  simp only [torusExp_apply, localLogInverseBranch]
  have hmul : (D : ℂ) * ((w i + (k i : ℂ) * (2 * Real.pi * Complex.I)) / (D : ℂ)) =
      w i + (k i : ℂ) * (2 * Real.pi * Complex.I) := mul_div_cancel₀ _ hD0
  rw [hmul, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]

/-- Exact `1/D` local logarithmic similarity: rescaling child log-displacements by `D`
recovers the parent log-displacement identically. -/
theorem localLogInverseBranch_exact_scaling
    {D : ℕ} (hD : 0 < D) (k : Fin 4 → ℤ) (w w₀ : Point4) (i : Fin 4) :
    (D : ℂ) * (localLogInverseBranch D k w i - localLogInverseBranch D k w₀ i) =
      w i - w₀ i := by
  have hD0 : (D : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD)
  unfold localLogInverseBranch
  field_simp [hD0]
  ring

end SelfSimilarCY
