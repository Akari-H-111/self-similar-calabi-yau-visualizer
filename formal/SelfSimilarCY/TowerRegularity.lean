import SelfSimilarCY.CriticalLocus
import Mathlib.Analysis.Calculus.Implicit

/-!
# Regularity, Invertible Pullback Differential, and Local 3-Fold Charts at Every Depth

This module establishes the full differential regularity of the entire
pullback tower `X_n = (P_D^n)⁻¹(X₀)`:

1. `coordinatePowerDifferential D z`: the explicit diagonal Fréchet differential
   `(dP_D|_z v)ᵢ = D · zᵢ^(D-1) · vᵢ`.
2. For `D ≥ 1` and `z ∈ T`, `dP_D|_z : ℂ⁴ ≃L[ℂ] ℂ⁴` is a continuous linear
   equivalence with nonzero Jacobian determinant `det(dP_D|_z) = D⁴ ∏ᵢ zᵢ^(D-1)`.
3. By the chain rule, `df_(D^n)|_z = dW_κ|_{P_(D^n)(z)} ∘ dP_(D^n)|_z`.
4. In the regular regime (`κ = 0 ∨ λ⁵ ≠ 5⁵ κ`), `df_(D^n)|_z` is surjective
   at EVERY point `z ∈ X_n` for EVERY depth `n : ℕ`.
5. Every level `X_n` admits a local `OpenPartialHomeomorph` chart identifying
   `X_n` near `z` with `{0} × ker(df_(D^n)|_z)`, where
   `Module.finrank ℂ (ker(df_(D^n)|_z)) = 3` (a complex 3-fold).
-/

namespace SelfSimilarCY

open scoped BigOperators Topology
open Filter

/-- Explicit diagonal Fréchet differential of `coordinatePower D` at `x : Point4`:
`v ↦ (D · xᵢ^(D-1) · vᵢ)`. -/
noncomputable def coordinatePowerDifferential (D : ℕ) (x : Point4) : Point4 →L[ℂ] Point4 :=
  ContinuousLinearMap.pi fun i =>
    ((D : ℂ) * x i ^ (D - 1)) • ContinuousLinearMap.proj (R := ℂ) i

@[simp]
theorem coordinatePowerDifferential_apply (D : ℕ) (x v : Point4) (i : Fin 4) :
    coordinatePowerDifferential D x v i = (D : ℂ) * x i ^ (D - 1) * v i := by
  simp [coordinatePowerDifferential, smul_eq_mul]

/-- `coordinatePower D` is `C^∞` everywhere on `ℂ⁴`. -/
theorem coordinatePower_contDiff (D : ℕ) (m : WithTop ℕ∞) :
    ContDiff ℂ m (coordinatePower D) := by
  rw [contDiff_pi]
  intro i
  change ContDiff ℂ m (fun z : Point4 => (z i) ^ D)
  exact (contDiff_apply ℂ ℂ i).pow D

/-- Strict Fréchet derivative of `coordinatePower D` at every `x : Point4`. -/
theorem coordinatePower_hasStrictFDerivAt (D : ℕ) (x : Point4) :
    HasStrictFDerivAt (coordinatePower D) (coordinatePowerDifferential D x) x := by
  unfold coordinatePower coordinatePowerDifferential
  rw [hasStrictFDerivAt_pi]
  intro i
  have hproj : HasStrictFDerivAt (fun z : Point4 => z i)
      (ContinuousLinearMap.proj (R := ℂ) i) x :=
    (ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i).hasStrictFDerivAt
  have hpow : HasStrictDerivAt (fun t : ℂ => t ^ D) ((D : ℂ) * x i ^ (D - 1)) (x i) :=
    hasStrictDerivAt_pow D (x i)
  simpa [Function.comp_def, smul_eq_mul] using
    hpow.comp_hasStrictFDerivAt x hproj

theorem coordinatePower_hasFDerivAt (D : ℕ) (x : Point4) :
    HasFDerivAt (coordinatePower D) (coordinatePowerDifferential D x) x :=
  (coordinatePower_hasStrictFDerivAt D x).hasFDerivAt

/-- For `D ≥ 1` and `z ∈ Torus4`, each diagonal entry `D · zᵢ^(D-1)` is nonzero. -/
theorem coordinatePowerDifferential_diag_ne_zero
    {D : ℕ} (hD : 0 < D) (z : Torus4) (i : Fin 4) :
    (D : ℂ) * (z i : ℂ) ^ (D - 1) ≠ 0 := by
  apply mul_ne_zero
  · exact Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD)
  · exact pow_ne_zero (D - 1) (z i).ne_zero

/-- Explicit inverse of `coordinatePowerDifferential D z.toPoint4` for `D > 0` and `z ∈ T`. -/
noncomputable def coordinatePowerDifferentialInv (D : ℕ) (z : Torus4) : Point4 →L[ℂ] Point4 :=
  ContinuousLinearMap.pi fun i =>
    (((D : ℂ) * (z i : ℂ) ^ (D - 1))⁻¹) • ContinuousLinearMap.proj (R := ℂ) i

/-- Continuous linear equivalence witnessing invertibility of `dP_D|_z` everywhere on `T`. -/
noncomputable def coordinatePowerDifferentialEquiv
    {D : ℕ} (hD : 0 < D) (z : Torus4) : Point4 ≃L[ℂ] Point4 :=
  ContinuousLinearEquiv.equivOfInverse
    (coordinatePowerDifferential D z.toPoint4)
    (coordinatePowerDifferentialInv D z)
    (by
      intro v
      funext i
      have hD0 : (D : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD)
      have hz0 : (z i : ℂ) ^ (D - 1) ≠ 0 := pow_ne_zero (D - 1) (z i).ne_zero
      simp only [coordinatePowerDifferentialInv, coordinatePowerDifferential,
        ContinuousLinearMap.pi_apply, smul_apply,
        ContinuousLinearMap.proj_apply, smul_eq_mul, Torus4.toPoint4_apply]
      field_simp [hD0, hz0])
    (by
      intro v
      funext i
      have hD0 : (D : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD)
      have hz0 : (z i : ℂ) ^ (D - 1) ≠ 0 := pow_ne_zero (D - 1) (z i).ne_zero
      simp only [coordinatePowerDifferentialInv, coordinatePowerDifferential,
        ContinuousLinearMap.pi_apply, smul_apply,
        ContinuousLinearMap.proj_apply, smul_eq_mul, Torus4.toPoint4_apply]
      field_simp [hD0, hz0])

@[simp]
theorem coordinatePowerDifferentialEquiv_toContinuousLinearMap
    {D : ℕ} (hD : 0 < D) (z : Torus4) :
    (coordinatePowerDifferentialEquiv hD z : Point4 →L[ℂ] Point4) =
      coordinatePowerDifferential D z.toPoint4 := rfl

theorem coordinatePowerDifferential_surjective
    {D : ℕ} (hD : 0 < D) (z : Torus4) :
    Function.Surjective (coordinatePowerDifferential D z.toPoint4) :=
  (coordinatePowerDifferentialEquiv hD z).surjective

theorem coordinatePowerDifferential_bijective
    {D : ℕ} (hD : 0 < D) (z : Torus4) :
    Function.Bijective (coordinatePowerDifferential D z.toPoint4) :=
  (coordinatePowerDifferentialEquiv hD z).bijective

/-- Explicit Jacobian determinant of `dP_D|_z`: `det(dP_D|_z) = D⁴ · ∏ᵢ zᵢ^(D-1)`. -/
theorem det_coordinatePowerDifferential (D : ℕ) (x : Point4) :
    LinearMap.det (coordinatePowerDifferential D x).toLinearMap =
      (D : ℂ) ^ 4 * ∏ i : Fin 4, x i ^ (D - 1) := by
  have hmat :
      LinearMap.toMatrix (Pi.basisFun ℂ (Fin 4)) (Pi.basisFun ℂ (Fin 4))
        (coordinatePowerDifferential D x).toLinearMap =
      Matrix.diagonal (fun i : Fin 4 => (D : ℂ) * x i ^ (D - 1)) := by
    ext i j
    simp [Matrix.diagonal_apply, coordinatePowerDifferential_apply, Pi.single_apply]
  rw [← LinearMap.det_toMatrix (Pi.basisFun ℂ (Fin 4)), hmat, Matrix.det_diagonal,
    Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin]

theorem det_coordinatePowerDifferential_ne_zero
    {D : ℕ} (hD : 0 < D) (z : Torus4) :
    LinearMap.det (coordinatePowerDifferential D z.toPoint4).toLinearMap ≠ 0 := by
  rw [det_coordinatePowerDifferential]
  apply mul_ne_zero
  · exact pow_ne_zero 4 (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hD))
  · exact Finset.prod_ne_zero_iff.mpr fun i _ => pow_ne_zero (D - 1) (z i).ne_zero

/-- Local biholomorphism / local homeomorphism of `P_D` at every torus point `z ∈ T`. -/
noncomputable def coordinatePowerLocalHomeomorph
    {D : ℕ} (hD : 0 < D) (z : Torus4) :
    OpenPartialHomeomorph Point4 Point4 :=
  HasStrictFDerivAt.toOpenPartialHomeomorph
    (f := coordinatePower D)
    (f' := coordinatePowerDifferentialEquiv hD z)
    (coordinatePower_hasStrictFDerivAt D z.toPoint4)

/-- Total Fréchet differential of the depth-`n` defining function `f_(D^n)` at `z ∈ T`. -/
noncomputable def stationaryTotalDifferential
    (D : ℕ) (κ : ℂ) (n : ℕ) (z : Torus4) : Point4 →L[ℂ] ℂ :=
  (laurentTotalDifferential κ (torusCoordinatePower (D ^ n) z)).comp
    (coordinatePowerDifferential (D ^ n) z.toPoint4)

/-- Strict Fréchet derivative of `f_(D^n)` at every torus point `z ∈ T` via the chain rule. -/
theorem stationaryLaurentPoint_hasStrictFDerivAt
    (D : ℕ) (κ lambda : ℂ) (n : ℕ) (z : Torus4) :
    HasStrictFDerivAt
      (stationaryLaurentPoint κ lambda (D ^ n))
      (stationaryTotalDifferential D κ n z)
      z.toPoint4 := by
  have hW : HasStrictFDerivAt (fun y : Point4 => laurentWPoint κ y - lambda)
      (laurentTotalDifferential κ (torusCoordinatePower (D ^ n) z))
      (coordinatePower (D ^ n) z.toPoint4) := by
    rw [← torusCoordinatePower_toPoint4]
    exact (laurentWPoint_hasStrictFDerivAt κ (torusCoordinatePower (D ^ n) z)).sub_const lambda
  exact hW.comp z.toPoint4 (coordinatePower_hasStrictFDerivAt (D ^ n) z.toPoint4)

/-- Chain-rule recursion: `df_(D^(n+1))|_z = df_(D^n)|_{P_D(z)} ∘ dP_D|_z`. -/
theorem stationaryTotalDifferential_succ
    (D : ℕ) (κ : ℂ) (n : ℕ) (z : Torus4) :
    stationaryTotalDifferential D κ (n + 1) z =
      (stationaryTotalDifferential D κ n (torusCoordinatePower D z)).comp
        (coordinatePowerDifferential D z.toPoint4) := by
  have h1 := stationaryLaurentPoint_hasStrictFDerivAt D κ 0 (n + 1) z
  have hcomp :
      stationaryLaurentPoint κ 0 (D ^ (n + 1)) =
        stationaryLaurentPoint κ 0 (D ^ n) ∘ coordinatePower D := by
    funext x
    unfold stationaryLaurentPoint
    have hpow : coordinatePower (D ^ (n + 1)) x = coordinatePower (D ^ n) (coordinatePower D x) := by
      funext i
      simp only [coordinatePower_apply, pow_succ]
      rw [mul_comm, pow_mul]
    simp [hpow]
  have h2 :
      HasStrictFDerivAt
        (stationaryLaurentPoint κ 0 (D ^ (n + 1)))
        ((stationaryTotalDifferential D κ n (torusCoordinatePower D z)).comp
          (coordinatePowerDifferential D z.toPoint4))
        z.toPoint4 := by
    rw [hcomp]
    have houter := stationaryLaurentPoint_hasStrictFDerivAt D κ 0 n (torusCoordinatePower D z)
    rw [torusCoordinatePower_toPoint4] at houter
    exact houter.comp z.toPoint4 (coordinatePower_hasStrictFDerivAt D z.toPoint4)
  exact h1.hasFDerivAt.unique h2.hasFDerivAt

/--
Global Tower Regularity Theorem:
In the regular regime (`κ = 0 ∨ λ⁵ ≠ 5⁵ κ`) and for every positive `D`,
the total complex Fréchet differential `df_(D^n)|_z` is surjective at EVERY
point `z ∈ X_n` for EVERY depth `n ∈ ℕ`.
-/
theorem stationaryTotalDifferential_surjective_on_tower
    {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    Function.Surjective (stationaryTotalDifferential D κ n z) := by
  have hbase : torusCoordinatePower (D ^ n) z ∈ baseFiber κ lambda := by
    simpa [concreteLevel_eq_preimage_baseFiber] using hz
  have hW : Function.Surjective (laurentTotalDifferential κ (torusCoordinatePower (D ^ n) z)) :=
    laurentTotalDifferential_surjective_on_baseFiber hbase hreg
  have hP : Function.Surjective (coordinatePowerDifferential (D ^ n) z.toPoint4) :=
    coordinatePowerDifferential_surjective (pow_pos hD n) z
  exact hW.comp hP

/--
Exact Complex Dimension 3 (Calabi–Yau 3-Fold Tangent Dimension) at Every Depth:
For every `n : ℕ` and every regular point `z ∈ X_n`, the tangent space
`T_z X_n = ker(df_(D^n)|_z)` has complex dimension `3`.
-/
theorem finrank_ker_stationaryTotalDifferential
    {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    Module.finrank ℂ (LinearMap.ker (stationaryTotalDifferential D κ n z).toLinearMap) = 3 := by
  have hsurj := stationaryTotalDifferential_surjective_on_tower hD hz hreg
  have hrange : LinearMap.range (stationaryTotalDifferential D κ n z).toLinearMap = ⊤ :=
    LinearMap.range_eq_top.mpr hsurj
  have hrankNull := LinearMap.finrank_range_add_finrank_ker
    (stationaryTotalDifferential D κ n z).toLinearMap
  rw [hrange, finrank_top, Module.finrank_self, Module.finrank_fin_fun] at hrankNull
  omega

/--
Local Implicit-Function Chart at Every Depth `n`:
Around every point `z ∈ X_n` in the regular regime, `ℂ⁴` is locally
homeomorphic to `ℂ × ker(df_(D^n)|_z)` with first coordinate `f_(D^n)`.
-/
noncomputable def towerRegularImplicitChart
    {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    OpenPartialHomeomorph Point4 (ℂ × (stationaryTotalDifferential D κ n z).ker) :=
  (stationaryLaurentPoint_hasStrictFDerivAt D κ lambda n z).implicitToOpenPartialHomeomorph
    (stationaryLaurentPoint κ lambda (D ^ n))
    (stationaryTotalDifferential D κ n z)
    (LinearMap.range_eq_top.mpr (stationaryTotalDifferential_surjective_on_tower hD hz hreg))

/-- Neighborhood-scoped local 3-fold slice characterization at EVERY depth `n`. -/
theorem eventually_mem_concreteLevel_iff_towerChart_fst_zero
    {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    ∀ᶠ x in 𝓝 z.toPoint4,
      x ∈ (towerRegularImplicitChart hD hz hreg).source ∧
        ((∃ w : Torus4, w ∈ concreteLevel D κ lambda n ∧ w.toPoint4 = x) ↔
          (towerRegularImplicitChart hD hz hreg x).fst = 0) := by
  have hsrc : (towerRegularImplicitChart hD hz hreg).source ∈ 𝓝 z.toPoint4 :=
    (towerRegularImplicitChart hD hz hreg).open_source.mem_nhds
      ((stationaryLaurentPoint_hasStrictFDerivAt D κ lambda n z).mem_implicitToOpenPartialHomeomorph_source
        (LinearMap.range_eq_top.mpr (stationaryTotalDifferential_surjective_on_tower hD hz hreg)))
  filter_upwards [hsrc, ambientTorusLocus_mem_nhds z] with x hxSrc hxTor
  refine ⟨hxSrc, ?_⟩
  have hfst : (towerRegularImplicitChart hD hz hreg x).fst =
      stationaryLaurentPoint κ lambda (D ^ n) x := by
    simp [towerRegularImplicitChart]
  rw [hfst]
  constructor
  · rintro ⟨w, hw, rfl⟩
    rw [stationaryLaurentPoint_toPoint4]
    exact hw
  · intro hzero
    refine ⟨pointToTorus4 x hxTor, ?_, pointToTorus4_toPoint4 x hxTor⟩
    rw [mem_concreteLevel_iff, ← stationaryLaurentPoint_toPoint4, pointToTorus4_toPoint4]
    exact hzero

end SelfSimilarCY
