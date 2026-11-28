import SelfSimilarCY.TowerRegularity
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import Mathlib.Topology.Covering.Basic
import Mathlib.Topology.Covering.Quotient

/-!
# Covering Deck Group of the Pullback Tower

The kernel of `P_D : T → T` is the group `μ_D⁴` of coordinatewise `D`-th roots of unity.
It acts freely on `T` with the fibers of `P_D` as orbits, so each fiber has `D⁴` points.
This action preserves every level `X_(n+1) = P_D⁻¹(X_n)`, and `P_D` is a genuine
topological covering map, as is its restriction `X_(n+1) → X_n`.
-/

namespace SelfSimilarCY

/-- Coordinatewise `D`-th roots of unity. -/
abbrev TorusRootsOfUnity4 (D : ℕ) := Fin 4 → rootsOfUnity D ℂ

theorem mem_torusPowerKernel_iff (D : ℕ) (g : Torus4) :
    g ∈ (torusCoordinatePowerHom D).ker ↔ ∀ i, g i ^ D = 1 := by
  simp [MonoidHom.mem_ker, funext_iff, torusCoordinatePower]

/-- The kernel of `P_D` is the group of coordinatewise `D`-th roots of unity. -/
def torusPowerKernelMulEquivRootsOfUnity (D : ℕ) :
    (torusCoordinatePowerHom D).ker ≃* TorusRootsOfUnity4 D where
  toFun g i := ⟨g.1 i, (mem_rootsOfUnity _ _).mpr ((mem_torusPowerKernel_iff D g.1).mp g.2 i)⟩
  invFun r := ⟨fun i => (r i : ℂˣ),
    (mem_torusPowerKernel_iff D _).mpr fun i => (mem_rootsOfUnity _ _).mp (r i).2⟩
  left_inv _ := rfl
  right_inv _ := rfl
  map_mul' _ _ := rfl

theorem natCard_torusPowerKernel_aux (D : ℕ) [NeZero D] :
    Nat.card (torusCoordinatePowerHom D).ker = D ^ 4 := by
  rw [Nat.card_congr (torusPowerKernelMulEquivRootsOfUnity D).toEquiv, Nat.card_pi]
  simp only [Finset.prod_const, Finset.card_univ, Fintype.card_fin, Complex.card_rootsOfUnity]

theorem natCard_torusCoordinatePowerKernel (D : ℕ) [NeZero D] :
    Nat.card (torusCoordinatePowerHom D).ker = D ^ 4 :=
  natCard_torusPowerKernel_aux D

theorem torusCoordinatePower_surjective {D : ℕ} (hD : 0 < D) :
    Function.Surjective (torusCoordinatePower D) := by
  intro y
  have : ∀ i, ∃ x : ℂˣ, x ^ D = y i := fun i => by
    obtain ⟨w, hw⟩ := IsAlgClosed.exists_pow_nat_eq (y i : ℂ) hD
    have hw0 : w ≠ 0 := by
      rintro rfl
      exact (y i).ne_zero (by simpa [hD.ne'] using hw.symm)
    exact ⟨Units.mk0 w hw0, Units.ext (by simpa using hw)⟩
  choose x hx using this
  exact ⟨x, funext hx⟩

theorem natCard_torusPowerFiber {D : ℕ} (hD : 0 < D) (y : Torus4) :
    Nat.card {x : Torus4 // torusCoordinatePower D x = y} = D ^ 4 := by
  have : NeZero D := ⟨hD.ne'⟩
  obtain ⟨x₀, hx₀⟩ := torusCoordinatePower_surjective hD y
  rw [← natCard_torusCoordinatePowerKernel]
  symm
  refine Nat.card_congr (Equiv.ofBijective
    (fun g => ⟨g.1 * x₀, ?_⟩) ⟨?_, ?_⟩)
  · rw [← torusCoordinatePowerHom_apply, map_mul, g.2, one_mul, torusCoordinatePowerHom_apply, hx₀]
  · intro a b h
    exact Subtype.ext (mul_right_cancel (congrArg Subtype.val h))
  · rintro ⟨x, hx⟩
    refine ⟨⟨x * x₀⁻¹, ?_⟩, Subtype.ext (inv_mul_cancel_right x x₀)⟩
    rw [MonoidHom.mem_ker, map_mul, map_inv]
    simp only [torusCoordinatePowerHom_apply, hx, hx₀, mul_inv_cancel]

/-- Deck transformations in the kernel of `P_D` preserve every level `X_(n+1)`. -/
theorem kernel_mul_mem_concreteLevel_succ_iff (D : ℕ) (κ lambda : ℂ) (n : ℕ)
    (g : (torusCoordinatePowerHom D).ker) (z : Torus4) :
    g.1 * z ∈ concreteLevel D κ lambda (n + 1) ↔ z ∈ concreteLevel D κ lambda (n + 1) := by
  have h : torusCoordinatePower D (g.1 * z) = torusCoordinatePower D z := by
    rw [← torusCoordinatePowerHom_apply, map_mul, g.2, one_mul]
    rfl
  simp only [concreteLevel_succ, Set.mem_preimage, h]

/-- The restricted one-step tower map `X_(n+1) → X_n`. -/
def towerStepMap (D : ℕ) (κ lambda : ℂ) (n : ℕ) :
    concreteLevel D κ lambda (n + 1) → concreteLevel D κ lambda n :=
  fun x => ⟨torusCoordinatePower D x.1, by simpa [concreteLevel_succ] using x.2⟩

@[simp]
theorem towerStepMap_val (D : ℕ) (κ lambda : ℂ) (n : ℕ)
    (x : concreteLevel D κ lambda (n + 1)) :
    (towerStepMap D κ lambda n x).1 = torusCoordinatePower D x.1 := rfl

theorem towerStepMap_surjective {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ) :
    Function.Surjective (towerStepMap D κ lambda n) := by
  rintro ⟨y, hy⟩
  obtain ⟨x, hx⟩ := torusCoordinatePower_surjective hD y
  exact ⟨⟨x, by simpa [concreteLevel_succ, hx] using hy⟩, Subtype.ext hx⟩

theorem natCard_towerStepMap_fiber {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ)
    (y : concreteLevel D κ lambda n) :
    Nat.card {x : concreteLevel D κ lambda (n + 1) // towerStepMap D κ lambda n x = y} =
      D ^ 4 := by
  rw [← natCard_torusPowerFiber hD y.1]
  refine Nat.card_congr
    { toFun := fun x => ⟨x.1.1, congrArg Subtype.val x.2⟩
      invFun := fun x => ⟨⟨x.1, by simp [concreteLevel_succ, x.2]⟩, Subtype.ext x.2⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }

/-- The `n`-step tower projection `X_n → X_0`. -/
def towerCompositeMap (D : ℕ) (κ lambda : ℂ) (n : ℕ) :
    concreteLevel D κ lambda n → baseFiber κ lambda :=
  fun x => ⟨torusCoordinatePower (D ^ n) x.1, by
    simpa [concreteLevel_eq_preimage_baseFiber] using x.2⟩

theorem towerCompositeMap_surjective {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ) :
    Function.Surjective (towerCompositeMap D κ lambda n) := by
  rintro ⟨y, hy⟩
  obtain ⟨x, hx⟩ := torusCoordinatePower_surjective (pow_pos hD n) y
  exact ⟨⟨x, by simpa [concreteLevel_eq_preimage_baseFiber, hx] using hy⟩, Subtype.ext hx⟩

theorem natCard_towerCompositeMap_fiber {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ)
    (y : baseFiber κ lambda) :
    Nat.card {x : concreteLevel D κ lambda n // towerCompositeMap D κ lambda n x = y} =
      D ^ (4 * n) := by
  have h := natCard_torusPowerFiber (pow_pos hD n) y.1
  rw [show D ^ (4 * n) = (D ^ n) ^ 4 by rw [← pow_mul, mul_comm], ← h]
  refine Nat.card_congr
    { toFun := fun x => ⟨x.1.1, congrArg Subtype.val x.2⟩
      invFun := fun x => ⟨⟨x.1, by
        simp [concreteLevel_eq_preimage_baseFiber, x.2]⟩, Subtype.ext x.2⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }

/-- `P_D` is continuous and open on `Torus4`. -/
theorem isOpenMap_torusCoordinatePower {D : ℕ} (hD : 0 < D) :
    IsOpenMap (torusCoordinatePower D) := by
  have hc : IsOpenMap (fun u : ℂˣ => u ^ D) := by
    have hp : IsOpenMap (fun w : ℂ => w ^ D) := by
      simpa using (Polynomial.isOpenQuotientMap_eval (Polynomial.X ^ D : Polynomial ℂ)
        (by simp [hD.ne'])).isOpenMap
    intro U hU
    rw [Units.isOpenEmbedding_val.isOpen_iff_image_isOpen]
    have : Units.val '' ((fun u : ℂˣ => u ^ D) '' U) = (fun w : ℂ => w ^ D) '' (Units.val '' U) := by
      simp [Set.image_image]
    rw [this]
    exact hp _ (Units.isOpenEmbedding_val.isOpenMap _ hU)
  exact IsOpenMap.piMap (f := fun _ : Fin 4 => fun u : ℂˣ => u ^ D) (fun _ => hc)
    (Filter.Eventually.of_forall fun _ y => by
      obtain ⟨x, hx⟩ := torusCoordinatePower_surjective hD (fun _ => y)
      exact ⟨x 0, congrFun hx 0⟩)

theorem isCoveringMap_torusCoordinatePower {D : ℕ} (hD : 0 < D) :
    IsCoveringMap (torusCoordinatePower D) := by
  have : NeZero D := ⟨hD.ne'⟩
  have hq : Topology.IsQuotientMap (torusCoordinatePowerHom D) :=
    (isOpenMap_torusCoordinatePower hD).isQuotientMap (by
      exact continuous_pi fun i => (continuous_apply i).pow D)
      (torusCoordinatePower_surjective hD)
  have hfin : Finite (torusCoordinatePowerHom D).ker := by
    have := natCard_torusCoordinatePowerKernel D
    exact Nat.finite_of_card_ne_zero (by rw [this]; positivity)
  exact (Topology.IsQuotientMap.isQuotientCoveringMap_of_isDiscrete_ker_monoidHom hq
    (Set.toFinite _).isDiscrete).isCoveringMap

theorem isCoveringMap_towerStepMap {D : ℕ} (hD : 0 < D) (κ lambda : ℂ) (n : ℕ) :
    IsCoveringMap (towerStepMap D κ lambda n) := by
  have h := (isCoveringMap_torusCoordinatePower hD).restrictPreimage (concreteLevel D κ lambda n)
  have e : concreteLevel D κ lambda (n + 1) = torusCoordinatePower D ⁻¹' concreteLevel D κ lambda n :=
    concreteLevel_succ D κ lambda n
  exact h.comp_homeomorph (Homeomorph.setCongr e)

end SelfSimilarCY
