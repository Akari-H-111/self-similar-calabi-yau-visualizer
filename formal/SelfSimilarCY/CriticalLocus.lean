import SelfSimilarCY.Superpotential

/-!
# Critical Locus, Discriminant, and Total Differential of `W_κ`

This module characterizes the critical points and critical values of the
Laurent superpotential `W_κ` on `T = (ℂˣ)⁴`:

- `∂ᵢ W_κ(z) = 1 - κ / (zᵢ ∏ⱼ zⱼ)`.
- Critical points are precisely diagonal points `z = (a, a, a, a)` with `a⁵ = κ`.
- For `κ ≠ 0`, a critical point exists on the level `W_κ = λ` if and only if
  the discriminant equation `λ⁵ = 5⁵ κ` holds.
- Outside the discriminant locus (`κ = 0 ∨ λ⁵ ≠ 5⁵ κ`), the total complex
  Fréchet differential `dW_κ|_z : ℂ⁴ →L[ℂ] ℂ` is surjective at every `z ∈ X₀`.
-/

namespace SelfSimilarCY

open scoped BigOperators

/-- Product of the three torus coordinates other than `i`. -/
def laurentComplementProduct (z : Torus4) (i : Fin 4) : ℂ :=
  ∏ j ∈ Finset.univ.erase i, (z j : ℂ)

/-- Sum of the three torus coordinates other than `i`. -/
def laurentComplementSum (z : Torus4) (i : Fin 4) : ℂ :=
  ∑ j ∈ Finset.univ.erase i, (z j : ℂ)

/-- One-variable slice of `W_κ` along coordinate `i`. -/
noncomputable def laurentCoordinateSlice (κ : ℂ) (z : Torus4) (i : Fin 4) (t : ℂ) : ℂ :=
  t + laurentComplementSum z i + κ * (t * laurentComplementProduct z i)⁻¹

/-- Partial derivative value `∂ᵢ W_κ(z)` in the direct derivative form. -/
noncomputable def laurentCoordinateDerivativeValue (κ : ℂ) (z : Torus4) (i : Fin 4) : ℂ :=
  1 + κ * (-(laurentComplementProduct z i) / (((z i : ℂ) * laurentComplementProduct z i) ^ 2))

/-- Coordinate critical predicate: all four partial derivatives vanish. -/
def IsLaurentCritical (κ : ℂ) (z : Torus4) : Prop :=
  ∀ i : Fin 4, laurentCoordinateDerivativeValue κ z i = 0

/-- Constant diagonal torus point `(a, a, a, a)`. -/
def diagonalTorus (a : ℂˣ) : Torus4 := fun _ => a

private theorem laurentComplementProduct_ne_zero (z : Torus4) (i : Fin 4) :
    laurentComplementProduct z i ≠ 0 := by
  unfold laurentComplementProduct
  exact Finset.prod_ne_zero_iff.mpr fun j _ => (z j).ne_zero

theorem hasDerivAt_laurentCoordinateSlice (κ : ℂ) (z : Torus4) (i : Fin 4) :
    HasDerivAt (laurentCoordinateSlice κ z i)
      (laurentCoordinateDerivativeValue κ z i) (z i : ℂ) := by
  have hP : laurentComplementProduct z i ≠ 0 := laurentComplementProduct_ne_zero z i
  have hzi : (z i : ℂ) ≠ 0 := (z i).ne_zero
  have hden : (z i : ℂ) * laurentComplementProduct z i ≠ 0 := mul_ne_zero hzi hP
  have hlin : DifferentiableAt ℂ (fun t : ℂ => t + laurentComplementSum z i) (z i : ℂ) :=
    differentiableAt_id.add_const _
  have hmul : DifferentiableAt ℂ (fun t : ℂ => t * laurentComplementProduct z i) (z i : ℂ) :=
    differentiableAt_id.mul_const _
  have hinv : DifferentiableAt ℂ (fun t : ℂ => (t * laurentComplementProduct z i)⁻¹) (z i : ℂ) :=
    hmul.inv hden
  have hscaled : DifferentiableAt ℂ
      (fun t : ℂ => κ * (t * laurentComplementProduct z i)⁻¹) (z i : ℂ) :=
    hinv.const_mul κ
  have hdiff : DifferentiableAt ℂ (laurentCoordinateSlice κ z i) (z i : ℂ) := hlin.add hscaled
  have hderiv : deriv (laurentCoordinateSlice κ z i) (z i : ℂ) =
      laurentCoordinateDerivativeValue κ z i := by
    unfold laurentCoordinateSlice laurentCoordinateDerivativeValue
    rw [deriv_fun_add hlin hscaled, deriv_add_const, deriv_id'',
      deriv_const_mul_field, deriv_fun_inv'' hmul hden, deriv_mul_const_field]
    simp
  rw [← hderiv]
  exact hdiff.hasDerivAt

theorem laurentCoordinateDerivativeValue_eq_formula (κ : ℂ) (z : Torus4) (i : Fin 4) :
    laurentCoordinateDerivativeValue κ z i = 1 - κ / ((z i : ℂ) * (∏ j, (z j : ℂ))) := by
  have hP := laurentComplementProduct_ne_zero z i
  have hzi := (z i).ne_zero
  have hprod := Finset.prod_erase_mul Finset.univ (fun j : Fin 4 => (z j : ℂ)) (Finset.mem_univ i)
  unfold laurentCoordinateDerivativeValue laurentComplementProduct at *
  rw [← hprod]
  field_simp [hzi, hP]
  ring

theorem isLaurentCritical_iff_equations (κ : ℂ) (z : Torus4) :
    IsLaurentCritical κ z ↔ ∀ i : Fin 4, 1 - κ / ((z i : ℂ) * (∏ j, (z j : ℂ))) = 0 := by
  unfold IsLaurentCritical
  simp only [laurentCoordinateDerivativeValue_eq_formula]

theorem isLaurentCritical_coordinate_product_eq
    {κ : ℂ} {z : Torus4} (hcrit : IsLaurentCritical κ z) (i : Fin 4) :
    (z i : ℂ) * (∏ j, (z j : ℂ)) = κ := by
  have hP : (∏ j, (z j : ℂ)) ≠ 0 := z.toPoint4_prod_ne_zero
  have hden : (z i : ℂ) * (∏ j, (z j : ℂ)) ≠ 0 := mul_ne_zero (z i).ne_zero hP
  have hi := (isLaurentCritical_iff_equations κ z).1 hcrit i
  have hdiv : κ / ((z i : ℂ) * (∏ j, (z j : ℂ))) = 1 := (sub_eq_zero.mp hi).symm
  calc
    (z i : ℂ) * (∏ j, (z j : ℂ))
        = (κ / ((z i : ℂ) * (∏ j, (z j : ℂ)))) * ((z i : ℂ) * (∏ j, (z j : ℂ))) := by
          rw [hdiv, one_mul]
    _ = κ := div_mul_cancel₀ κ hden

theorem isLaurentCritical_coord_eq
    {κ : ℂ} {z : Torus4} (hcrit : IsLaurentCritical κ z) (i j : Fin 4) :
    z i = z j := by
  apply Units.ext
  have hP : (∏ k, (z k : ℂ)) ≠ 0 := z.toPoint4_prod_ne_zero
  apply mul_right_cancel₀ hP
  calc
    (z i : ℂ) * (∏ k, (z k : ℂ)) = κ := isLaurentCritical_coordinate_product_eq hcrit i
    _ = (z j : ℂ) * (∏ k, (z k : ℂ)) := (isLaurentCritical_coordinate_product_eq hcrit j).symm

theorem isLaurentCritical_pow_five_eq
    {κ : ℂ} {z : Torus4} (hcrit : IsLaurentCritical κ z) :
    ((z 0 : ℂ) ^ 5) = κ := by
  have h0 := isLaurentCritical_coordinate_product_eq hcrit (0 : Fin 4)
  have h1 := isLaurentCritical_coord_eq hcrit (1 : Fin 4) 0
  have h2 := isLaurentCritical_coord_eq hcrit (2 : Fin 4) 0
  have h3 := isLaurentCritical_coord_eq hcrit (3 : Fin 4) 0
  simp only [Fin.prod_univ_four] at h0
  rw [h1, h2, h3] at h0
  calc
    (z 0 : ℂ) ^ 5 = (z 0 : ℂ) * ((z 0 : ℂ) * (z 0 : ℂ) * (z 0 : ℂ) * (z 0 : ℂ)) := by ring
    _ = κ := h0

theorem isLaurentCritical_diagonal_of_pow_five_eq
    (κ : ℂ) (a : ℂˣ) (hpow : (a : ℂ) ^ 5 = κ) :
    IsLaurentCritical κ (diagonalTorus a) := by
  rw [isLaurentCritical_iff_equations]
  intro i
  simp only [diagonalTorus, Fin.prod_univ_four]
  rw [← hpow]
  field_simp [a.ne_zero]
  ring

theorem laurentW_diagonal_of_pow_five_eq
    (κ : ℂ) (a : ℂˣ) (hpow : (a : ℂ) ^ 5 = κ) :
    laurentW κ (diagonalTorus a) = 5 * (a : ℂ) := by
  rw [laurentW_eq_expanded]
  simp only [diagonalTorus]
  rw [← hpow]
  field_simp [a.ne_zero]
  ring

theorem critical_on_level_implies_discriminant
    {κ lambda : ℂ} {z : Torus4}
    (hlevel : laurentW κ z = lambda) (hcrit : IsLaurentCritical κ z) :
    lambda ^ 5 = (5 : ℂ) ^ 5 * κ := by
  have hz : z = diagonalTorus (z 0) := funext fun i => isLaurentCritical_coord_eq hcrit i 0
  have hpow := isLaurentCritical_pow_five_eq hcrit
  have hlambda : lambda = 5 * (z 0 : ℂ) := by
    rw [← hlevel, hz]
    exact laurentW_diagonal_of_pow_five_eq κ (z 0) hpow
  rw [hlambda, mul_pow, hpow]

theorem no_laurentCritical_zero (z : Torus4) : ¬ IsLaurentCritical 0 z := by
  intro hcrit
  have h := isLaurentCritical_pow_five_eq hcrit
  exact pow_ne_zero 5 (z 0).ne_zero h

/-- Exact discriminant criterion for `κ ≠ 0`: critical points on level `λ` exist iff `λ⁵ = 5⁵ κ`. -/
theorem exists_critical_on_level_iff_discriminant {κ lambda : ℂ} (hκ : κ ≠ 0) :
    (∃ z : Torus4, laurentW κ z = lambda ∧ IsLaurentCritical κ z) ↔
      lambda ^ 5 = (5 : ℂ) ^ 5 * κ := by
  constructor
  · rintro ⟨z, hlevel, hcrit⟩
    exact critical_on_level_implies_discriminant hlevel hcrit
  · intro hdisc
    have h5 : (5 : ℂ) ≠ 0 := by norm_num
    have haPow : (lambda / 5) ^ 5 = κ := by
      rw [div_pow, hdisc]
      field_simp [h5]
    have ha0 : lambda / 5 ≠ 0 := by
      intro ha
      apply hκ
      rw [← haPow, ha]
      norm_num
    let a : ℂˣ := Units.mk0 (lambda / 5) ha0
    refine ⟨diagonalTorus a, ?_, isLaurentCritical_diagonal_of_pow_five_eq κ a haPow⟩
    rw [laurentW_diagonal_of_pow_five_eq κ a haPow]
    change 5 * (lambda / 5) = lambda
    field_simp [h5]

theorem noCriticalPointOnBaseFiber {κ lambda : ℂ}
    (hdisc : lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    ¬ ∃ z : Torus4, z ∈ baseFiber κ lambda ∧ IsLaurentCritical κ z := by
  rintro ⟨z, hz, hcrit⟩
  exact hdisc (critical_on_level_implies_discriminant hz hcrit)

/-- Smoothness (`C^∞`) of the ambient Laurent function `W_κ` at every torus point. -/
theorem laurentWPoint_contDiffAt (κ : ℂ) (z : Torus4) (m : WithTop ℕ∞) :
    ContDiffAt ℂ m (laurentWPoint κ) z.toPoint4 := by
  have hprod : (∏ i, z.toPoint4 i) ≠ 0 := z.toPoint4_prod_ne_zero
  unfold laurentWPoint
  fun_prop

theorem differentiableAt_laurentWPoint (κ : ℂ) (z : Torus4) :
    DifferentiableAt ℂ (laurentWPoint κ) z.toPoint4 :=
  (laurentWPoint_contDiffAt κ z 1).differentiableAt (by simp)

/-- Total complex Fréchet differential `dW_κ|_z : ℂ⁴ →L[ℂ] ℂ`. -/
noncomputable def laurentTotalDifferential (κ : ℂ) (z : Torus4) : Point4 →L[ℂ] ℂ :=
  fderiv ℂ (laurentWPoint κ) z.toPoint4

theorem laurentWPoint_hasStrictFDerivAt (κ : ℂ) (z : Torus4) :
    HasStrictFDerivAt (laurentWPoint κ) (laurentTotalDifferential κ z) z.toPoint4 :=
  (laurentWPoint_contDiffAt κ z 1).hasStrictFDerivAt (by simp)

theorem laurentWPoint_update_eq_coordinateSlice
    (κ : ℂ) (z : Torus4) (i : Fin 4) (t : ℂ) :
    laurentWPoint κ (Function.update z.toPoint4 i t) = laurentCoordinateSlice κ z i t := by
  unfold laurentWPoint laurentCoordinateSlice laurentComplementSum laurentComplementProduct
  rw [Finset.sum_update_of_mem (Finset.mem_univ i), Finset.prod_update_of_mem (Finset.mem_univ i)]
  simp only [Finset.sdiff_singleton_eq_erase]
  simp [Torus4.toPoint4, div_eq_mul_inv, mul_inv_rev, mul_comm]

theorem laurentTotalDifferential_apply_single (κ : ℂ) (z : Torus4) (i : Fin 4) :
    laurentTotalDifferential κ z (Pi.single i (1 : ℂ)) =
      laurentCoordinateDerivativeValue κ z i := by
  have hupdate : Function.update z.toPoint4 i (z i : ℂ) = z.toPoint4 :=
    Function.update_eq_self i z.toPoint4
  have hchain :
      deriv (fun t : ℂ => laurentWPoint κ (Function.update z.toPoint4 i t)) (z i : ℂ) =
        laurentTotalDifferential κ z (Pi.single i (1 : ℂ)) := by
    change deriv (laurentWPoint κ ∘ Function.update z.toPoint4 i) (z i : ℂ) =
      laurentTotalDifferential κ z (Pi.single i (1 : ℂ))
    rw [fderiv_comp_deriv (z i : ℂ)
      (by rw [hupdate]; exact differentiableAt_laurentWPoint κ z)
      (hasDerivAt_update z.toPoint4 i (z i : ℂ)).differentiableAt,
      deriv_update, hupdate]
    rfl
  have hfun : (fun t : ℂ => laurentWPoint κ (Function.update z.toPoint4 i t)) =
      laurentCoordinateSlice κ z i :=
    funext fun t => laurentWPoint_update_eq_coordinateSlice κ z i t
  rw [hfun] at hchain
  exact hchain.symm.trans (hasDerivAt_laurentCoordinateSlice κ z i).deriv

theorem isLaurentCritical_iff_totalDifferential_eq_zero (κ : ℂ) (z : Torus4) :
    IsLaurentCritical κ z ↔ laurentTotalDifferential κ z = 0 := by
  constructor
  · intro hcrit
    ext v
    classical
    have hv : v = ∑ i, v i • Pi.single i (1 : ℂ) := by
      funext j
      simp [Finset.sum_apply, Pi.single_apply]
    rw [hv, map_sum]
    apply Finset.sum_eq_zero
    intro i _
    rw [map_smul, laurentTotalDifferential_apply_single, hcrit i, smul_zero]
  · intro hzero i
    have hi := congrArg (fun L : Point4 →L[ℂ] ℂ => L (Pi.single i (1 : ℂ))) hzero
    simpa [laurentTotalDifferential_apply_single] using hi

theorem laurentTotalDifferential_ne_zero_of_regular_regime
    {κ lambda : ℂ} {z : Torus4}
    (hz : z ∈ baseFiber κ lambda)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    laurentTotalDifferential κ z ≠ 0 := by
  intro hzero
  have hcrit := (isLaurentCritical_iff_totalDifferential_eq_zero κ z).2 hzero
  rcases hreg with rfl | hdisc
  · exact no_laurentCritical_zero z hcrit
  · exact noCriticalPointOnBaseFiber hdisc ⟨z, hz, hcrit⟩

/-- Any nonzero complex linear functional `ℂ⁴ →L[ℂ] ℂ` is surjective. -/
theorem continuousLinearMap_to_complex_surjective_of_ne_zero
    (L : Point4 →L[ℂ] ℂ) (hL : L ≠ 0) :
    Function.Surjective L := by
  have hex : ∃ v : Point4, L v ≠ 0 := by
    by_contra h
    apply hL
    ext v
    simpa using not_ne_iff.mp (not_exists.mp h v)
  obtain ⟨v, hv⟩ := hex
  intro y
  refine ⟨(y / L v) • v, ?_⟩
  simp [hv]

/-- Regular-regime surjectivity of `dW_κ|_z` at every point of `X₀`. -/
theorem laurentTotalDifferential_surjective_on_baseFiber
    {κ lambda : ℂ} {z : Torus4}
    (hz : z ∈ baseFiber κ lambda)
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    Function.Surjective (laurentTotalDifferential κ z) :=
  continuousLinearMap_to_complex_surjective_of_ne_zero _
    (laurentTotalDifferential_ne_zero_of_regular_regime hz hreg)

end SelfSimilarCY
