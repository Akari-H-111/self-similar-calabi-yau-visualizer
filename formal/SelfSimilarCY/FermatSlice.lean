import SelfSimilarCY.Torus
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Fermat Quintic Cross-Section (Hanson 1994)

This module formally verifies the exact algebraic membership of the 25-patch
Hanson parametrization of the Fermat quintic Calabi–Yau cross-section

`Z₀⁵ + Z₁⁵ + Z₂⁵ + Z₃⁵ + Z₄⁵ = 0`

with `Z₀ = 1` and `z₃ = z₄ = -1`, reducing to `z₁⁵ + z₂⁵ = 1`.
For every real parameter pair `(θ, ξ)` and every fifth-root phase index
`(k₁, k₂) ∈ Fin 5 × Fin 5`, the parametrized point lies identically on the
Fermat quintic hypersurface.
-/

namespace SelfSimilarCY

open scoped BigOperators

/-- Affine Fermat quintic polynomial `1 + z₁⁵ + z₂⁵ + z₃⁵ + z₄⁵` on `ℂ⁴`. -/
def fermatQuintic (z : Point4) : ℂ :=
  1 + ∑ i : Fin 4, z i ^ 5

/-- The fifth root of unity `ζ₅^k = exp(2πi k / 5)`. -/
noncomputable def fifthRootPhase (k : Fin 5) : ℂ :=
  Complex.exp (2 * Real.pi * Complex.I * (k : ℂ) / 5)

theorem fifthRootPhase_pow_five (k : Fin 5) :
    fifthRootPhase k ^ 5 = 1 := by
  unfold fifthRootPhase
  rw [← Complex.exp_nat_mul]
  have harg : (5 : ℕ) * (2 * Real.pi * Complex.I * (k : ℂ) / 5) =
      ((k : ℕ) : ℂ) * (2 * Real.pi * Complex.I) := by
    push_cast
    ring
  rw [harg]
  simpa [mul_comm] using Complex.exp_nat_mul_two_pi_mul_I (k : ℕ)

/-- Principal fifth-root square `(u ^ (1/5)) ^ 2`, which satisfies `((u ^ (1/5)) ^ 2) ^ 5 = u ^ 2`. -/
noncomputable def principalTwoFifths (u : ℂ) : ℂ :=
  (u ^ ((5 : ℂ)⁻¹)) ^ 2

theorem principalTwoFifths_pow_five (u : ℂ) :
    principalTwoFifths u ^ 5 = u ^ 2 := by
  unfold principalTwoFifths
  rw [← pow_mul, mul_comm 2 5, pow_mul]
  have h5 : (5 : ℕ) ≠ 0 := by norm_num
  rw [show (u ^ ((5 : ℂ)⁻¹)) ^ (5 : ℕ) = u from Complex.cpow_nat_inv_pow u h5]

/-- Complex Hanson coordinate `u₁(θ, ξ) = cos(θ - iξ)`. -/
noncomputable def hansonU1 (theta xi : ℝ) : ℂ :=
  Complex.cos ((theta : ℂ) - Complex.I * (xi : ℂ))

/-- Complex Hanson coordinate `u₂(θ, ξ) = sin(θ - iξ)`. -/
noncomputable def hansonU2 (theta xi : ℝ) : ℂ :=
  Complex.sin ((theta : ℂ) - Complex.I * (xi : ℂ))

theorem hanson_trig_pythagorean (theta xi : ℝ) :
    hansonU1 theta xi ^ 2 + hansonU2 theta xi ^ 2 = 1 := by
  unfold hansonU1 hansonU2
  rw [add_comm]
  exact Complex.sin_sq_add_cos_sq _

/-- The `(k₁, k₂)` phase patch of the Fermat quintic cross-section in `ℂ⁴`. -/
noncomputable def fermatPatchPoint (k₁ k₂ : Fin 5) (theta xi : ℝ) : Point4 :=
  ![fifthRootPhase k₁ * principalTwoFifths (hansonU1 theta xi),
    fifthRootPhase k₂ * principalTwoFifths (hansonU2 theta xi),
    (-1 : ℂ),
    (-1 : ℂ)]

/-- Exact cross-section equation `z₁⁵ + z₂⁵ = 1` for every phase patch `(k₁, k₂)` and `(θ, ξ)`. -/
theorem fermatPatchPoint_reduced_eq (k₁ k₂ : Fin 5) (theta xi : ℝ) :
    fermatPatchPoint k₁ k₂ theta xi 0 ^ 5 + fermatPatchPoint k₁ k₂ theta xi 1 ^ 5 = 1 := by
  simp only [fermatPatchPoint, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
    mul_pow, fifthRootPhase_pow_five, one_mul, principalTwoFifths_pow_five]
  exact hanson_trig_pythagorean theta xi

/-- Exact Fermat quintic hypersurface membership `1 + ∑ zᵢ⁵ = 0` for all 25 patches. -/
theorem fermatQuintic_fermatPatchPoint (k₁ k₂ : Fin 5) (theta xi : ℝ) :
    fermatQuintic (fermatPatchPoint k₁ k₂ theta xi) = 0 := by
  unfold fermatQuintic
  rw [Fin.sum_univ_four]
  have hred := fermatPatchPoint_reduced_eq k₁ k₂ theta xi
  have h2 : fermatPatchPoint k₁ k₂ theta xi 2 = -1 := rfl
  have h3 : fermatPatchPoint k₁ k₂ theta xi 3 = -1 := rfl
  rw [h2, h3]
  linear_combination hred

end SelfSimilarCY
