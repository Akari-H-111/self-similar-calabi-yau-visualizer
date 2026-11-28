import SelfSimilarCY.Torus

/-!
# Mirror Laurent Superpotential and Pullback Tower

This module defines the Landau–Ginzburg Laurent superpotential on `T = (ℂˣ)⁴`,

`W_κ(z) = z₁ + z₂ + z₃ + z₄ + κ / (z₁ z₂ z₃ z₄)`,

its base fiber `X₀ = W_κ⁻¹(λ)`, the stationary family `f_N(z) = W_κ(z^N) - λ`,
the pullback tower `X_n = (P_D^n)⁻¹(X₀)`, and the exact quadratic lift identity
used to sample two-parameter slices of `X₀`.
-/

namespace SelfSimilarCY

open scoped BigOperators

/-- The four-variable Laurent superpotential `W_κ(z) = ∑ᵢ zᵢ + κ / ∏ᵢ zᵢ` on `Torus4`. -/
noncomputable def laurentW (κ : ℂ) (z : Torus4) : ℂ :=
  (∑ i, (z i : ℂ)) + κ / (∏ i, (z i : ℂ))

@[simp]
theorem laurentW_apply (κ : ℂ) (z : Torus4) :
    laurentW κ z = (∑ i, (z i : ℂ)) + κ / (∏ i, (z i : ℂ)) := rfl

theorem laurentW_eq_expanded (κ : ℂ) (z : Torus4) :
    laurentW κ z =
      (z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
        κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) := by
  simp [laurentW, Fin.sum_univ_four, Fin.prod_univ_four]

/-- Ambient extension of `W_κ` to `Point4 = ℂ⁴` for differential calculus. -/
noncomputable def laurentWPoint (κ : ℂ) (x : Point4) : ℂ :=
  (∑ i, x i) + κ / (∏ i, x i)

@[simp]
theorem laurentWPoint_toPoint4 (κ : ℂ) (z : Torus4) :
    laurentWPoint κ z.toPoint4 = laurentW κ z := rfl

/-- The base hypersurface fiber `X₀ = W_κ⁻¹(λ) ⊆ T`. -/
def baseFiber (κ lambda : ℂ) : Set Torus4 :=
  {z | laurentW κ z = lambda}

@[simp]
theorem mem_baseFiber_iff (κ lambda : ℂ) (z : Torus4) :
    z ∈ baseFiber κ lambda ↔ laurentW κ z = lambda := Iff.rfl

theorem baseFiber_eq_preimage_singleton (κ lambda : ℂ) :
    baseFiber κ lambda = laurentW κ ⁻¹' ({lambda} : Set ℂ) := by
  ext z
  simp [baseFiber]

/-- The stationary Laurent family `f_N(z) = ∑ᵢ zᵢ^N + κ / (∏ᵢ zᵢ)^N - λ`. -/
noncomputable def stationaryLaurent (κ lambda : ℂ) (N : ℕ) (z : Torus4) : ℂ :=
  (∑ i, (z i : ℂ) ^ N) + κ / ((∏ i, (z i : ℂ)) ^ N) - lambda

/-- Ambient extension of the stationary Laurent function to `Point4`. -/
noncomputable def stationaryLaurentPoint (κ lambda : ℂ) (N : ℕ) (x : Point4) : ℂ :=
  laurentWPoint κ (coordinatePower N x) - lambda

@[simp]
theorem stationaryLaurentPoint_toPoint4 (κ lambda : ℂ) (N : ℕ) (z : Torus4) :
    stationaryLaurentPoint κ lambda N z.toPoint4 = stationaryLaurent κ lambda N z := by
  unfold stationaryLaurentPoint laurentWPoint stationaryLaurent coordinatePower
  simp [Torus4.toPoint4, Finset.prod_pow]

@[simp]
theorem stationaryLaurent_one (κ lambda : ℂ) (z : Torus4) :
    stationaryLaurent κ lambda 1 z = laurentW κ z - lambda := by
  simp [stationaryLaurent, laurentW]

/-- Core stationary invariance identity: `f_N(P_D z) = f_(D * N)(z)`. -/
theorem stationaryLaurent_torusCoordinatePower
    (κ lambda : ℂ) (N D : ℕ) (z : Torus4) :
    stationaryLaurent κ lambda N (torusCoordinatePower D z) =
      stationaryLaurent κ lambda (D * N) z := by
  change
    (∑ i, ((z i : ℂ) ^ D) ^ N) +
        κ / ((∏ i, (z i : ℂ) ^ D) ^ N) - lambda =
      (∑ i, (z i : ℂ) ^ (D * N)) +
        κ / ((∏ i, (z i : ℂ)) ^ (D * N)) - lambda
  rw [← Finset.prod_pow]
  simp only [← pow_mul]
  rw [Finset.prod_pow]

/-- Abstract pullback tower on `Point4`. -/
def pullbackTower (D : ℕ) (X : Set Point4) : ℕ → Set Point4
  | 0 => X
  | Nat.succ n => coordinatePower D ⁻¹' pullbackTower D X n

theorem pullbackTower_eq_iterate_preimage (D : ℕ) (X : Set Point4) (n : ℕ) :
    pullbackTower D X n = ((coordinatePower D)^[n]) ⁻¹' X := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change coordinatePower D ⁻¹' pullbackTower D X n =
      ((coordinatePower D)^[n.succ]) ⁻¹' X
    rw [ih, Function.iterate_succ, Set.preimage_comp]

theorem pullbackTower_eq_coordinatePower_preimage (D : ℕ) (X : Set Point4) (n : ℕ) :
    pullbackTower D X n = (coordinatePower (D ^ n)) ⁻¹' X := by
  rw [pullbackTower_eq_iterate_preimage, coordinatePower_iterate]

/-- The depth-`n` concrete Calabi–Yau hypersurface `X_n = {z ∈ T | f_(D^n)(z) = 0}`. -/
def concreteLevel (D : ℕ) (κ lambda : ℂ) (n : ℕ) : Set Torus4 :=
  {z | stationaryLaurent κ lambda (D ^ n) z = 0}

@[simp]
theorem mem_concreteLevel_iff (D : ℕ) (κ lambda : ℂ) (n : ℕ) (z : Torus4) :
    z ∈ concreteLevel D κ lambda n ↔ stationaryLaurent κ lambda (D ^ n) z = 0 := Iff.rfl

@[simp]
theorem concreteLevel_zero (D : ℕ) (κ lambda : ℂ) :
    concreteLevel D κ lambda 0 = baseFiber κ lambda := by
  ext z
  change stationaryLaurent κ lambda (D ^ 0) z = 0 ↔ laurentW κ z = lambda
  simp only [pow_zero, stationaryLaurent_one, sub_eq_zero]

/-- One-step pullback recurrence: `X_(n+1) = P_D⁻¹(X_n)`. -/
theorem concreteLevel_succ (D : ℕ) (κ lambda : ℂ) (n : ℕ) :
    concreteLevel D κ lambda n.succ =
      torusCoordinatePower D ⁻¹' concreteLevel D κ lambda n := by
  ext z
  simp only [concreteLevel, Set.mem_ofPred_eq, Set.mem_preimage]
  rw [stationaryLaurent_torusCoordinatePower, pow_succ, Nat.mul_comm (D ^ n) D]

/-- Closed-form tower identity: `X_n = (P_(D^n))⁻¹(X₀)`. -/
theorem concreteLevel_eq_preimage_baseFiber (D : ℕ) (κ lambda : ℂ) (n : ℕ) :
    concreteLevel D κ lambda n =
      torusCoordinatePower (D ^ n) ⁻¹' baseFiber κ lambda := by
  ext z
  simp only [mem_concreteLevel_iff, Set.mem_preimage, mem_baseFiber_iff]
  have h := stationaryLaurent_torusCoordinatePower κ lambda 1 (D ^ n) z
  simp only [stationaryLaurent_one, mul_one] at h
  rw [← h, sub_eq_zero]

/--
Exact quadratic lift characterization of `X₀`:
for any nonzero `z₁, z₂, z₃` and nonzero `z₄`, the Laurent fiber equation
`W_κ(z₁, z₂, z₃, z₄) = λ` is equivalent to the quadratic equation
`z₄² - (λ - z₁ - z₂ - z₃) z₄ + κ / (z₁ z₂ z₃) = 0`.
-/
theorem quadraticLift_iff_mem_baseFiber
    (κ lambda : ℂ) (z : Torus4) :
    z ∈ baseFiber κ lambda ↔
      (z 3 : ℂ) ^ 2 - (lambda - (z 0 : ℂ) - (z 1 : ℂ) - (z 2 : ℂ)) * (z 3 : ℂ) +
        κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ)) = 0 := by
  rw [mem_baseFiber_iff, laurentW_eq_expanded]
  have h0 : (z 0 : ℂ) ≠ 0 := (z 0).ne_zero
  have h1 : (z 1 : ℂ) ≠ 0 := (z 1).ne_zero
  have h2 : (z 2 : ℂ) ≠ 0 := (z 2).ne_zero
  have h3 : (z 3 : ℂ) ≠ 0 := (z 3).ne_zero
  have h012 : (z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) ≠ 0 :=
    mul_ne_zero (mul_ne_zero h0 h1) h2
  have h0123 : (z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ) ≠ 0 :=
    mul_ne_zero h012 h3
  constructor
  · intro hW
    have hsub :
        (z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) - lambda = 0 :=
      sub_eq_zero.mpr hW
    have hmul :
        (z 3 : ℂ) * ((z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) - lambda) = 0 := by
      rw [hsub, mul_zero]
    have hident :
        (z 3 : ℂ) ^ 2 - (lambda - (z 0 : ℂ) - (z 1 : ℂ) - (z 2 : ℂ)) * (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ)) =
        (z 3 : ℂ) * ((z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) - lambda) := by
      field_simp [h012, h3]
      ring
    rw [hident, hmul]
  · intro hQ
    have hident :
        (z 3 : ℂ) * ((z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) - lambda) =
        (z 3 : ℂ) ^ 2 - (lambda - (z 0 : ℂ) - (z 1 : ℂ) - (z 2 : ℂ)) * (z 3 : ℂ) +
          κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ)) := by
      field_simp [h012, h3]
      ring
    have hmul : (z 3 : ℂ) * ((z 0 : ℂ) + (z 1 : ℂ) + (z 2 : ℂ) + (z 3 : ℂ) +
        κ / ((z 0 : ℂ) * (z 1 : ℂ) * (z 2 : ℂ) * (z 3 : ℂ)) - lambda) = 0 := by
      rw [hident, hQ]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hmul).resolve_left h3)

/-- When `κ ≠ 0`, every root `z₄` of the quadratic lift equation is automatically nonzero. -/
theorem quadraticLift_root_ne_zero
    {κ lambda z₁ z₂ z₃ z₄ : ℂ}
    (hκ : κ ≠ 0) (h1 : z₁ ≠ 0) (h2 : z₂ ≠ 0) (h3 : z₃ ≠ 0)
    (hQ : z₄ ^ 2 - (lambda - z₁ - z₂ - z₃) * z₄ + κ / (z₁ * z₂ * z₃) = 0) :
    z₄ ≠ 0 := by
  intro hz4
  rw [hz4] at hQ
  simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero,
    sub_zero, zero_add] at hQ
  exact div_ne_zero hκ (mul_ne_zero (mul_ne_zero h1 h2) h3) hQ

end SelfSimilarCY
