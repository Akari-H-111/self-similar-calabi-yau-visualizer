import Mathlib

/-!
# Complex Torus and Coordinate-Power Endomorphism

This module defines the four-dimensional complex algebraic torus
`T = (ℂˣ)⁴` embedded in `ℂ⁴ = Fin 4 → ℂ` and the coordinatewise `D`-th
power endomorphism

`P_D(z₁, z₂, z₃, z₄) = (z₁^D, z₂^D, z₃^D, z₄^D)`.

We prove the iteration law `P_D^[n] = P_(D^n)` on both `ℂ⁴` and `T`,
along with the open nonzero-coordinate locus bridge between `T` and `ℂ⁴`.
-/

namespace SelfSimilarCY

open scoped BigOperators Topology

/-- The ambient four-dimensional complex coordinate space `ℂ⁴`. -/
abbrev Point4 := Fin 4 → ℂ

/-- The four-dimensional complex algebraic torus `T = (ℂˣ)⁴`. -/
abbrev Torus4 := Fin 4 → ℂˣ

/-- Canonical inclusion `T ↪ ℂ⁴` forgetting the unit witnesses. -/
def Torus4.toPoint4 (z : Torus4) : Point4 :=
  fun i => (z i : ℂ)

@[simp]
theorem Torus4.toPoint4_apply (z : Torus4) (i : Fin 4) :
    z.toPoint4 i = (z i : ℂ) := rfl

theorem Torus4.toPoint4_ne_zero (z : Torus4) (i : Fin 4) :
    z.toPoint4 i ≠ 0 :=
  (z i).ne_zero

theorem Torus4.toPoint4_prod_ne_zero (z : Torus4) :
    (∏ i, z.toPoint4 i) ≠ 0 :=
  Finset.prod_ne_zero_iff.mpr fun i _ => z.toPoint4_ne_zero i

theorem Torus4.toPoint4_injective : Function.Injective Torus4.toPoint4 := by
  intro z w h
  funext i
  apply Units.ext
  simpa [Torus4.toPoint4] using congrFun h i

/-- The open nonzero-coordinate locus `{x ∈ ℂ⁴ | ∏ᵢ xᵢ ≠ 0}` corresponding to `T`. -/
def ambientTorusLocus : Set Point4 :=
  {x | (∏ i, x i) ≠ 0}

theorem Torus4.toPoint4_mem_ambientTorusLocus (z : Torus4) :
    z.toPoint4 ∈ ambientTorusLocus :=
  z.toPoint4_prod_ne_zero

theorem isOpen_ambientTorusLocus : IsOpen ambientTorusLocus := by
  unfold ambientTorusLocus
  exact (isOpen_ne : IsOpen {w : ℂ | w ≠ 0}).preimage (by fun_prop)

theorem ambientTorusLocus_mem_nhds (z : Torus4) :
    ambientTorusLocus ∈ 𝓝 z.toPoint4 :=
  isOpen_ambientTorusLocus.mem_nhds z.toPoint4_mem_ambientTorusLocus

/-- Canonical lift of an ambient point in `ambientTorusLocus` back to `Torus4`. -/
noncomputable def pointToTorus4 (x : Point4) (hx : x ∈ ambientTorusLocus) : Torus4 :=
  fun i => Units.mk0 (x i) (Finset.prod_ne_zero_iff.mp hx i (Finset.mem_univ i))

@[simp]
theorem pointToTorus4_toPoint4 (x : Point4) (hx : x ∈ ambientTorusLocus) :
    (pointToTorus4 x hx).toPoint4 = x := by
  funext i
  rfl

theorem mem_ambientTorusLocus_iff_exists_toPoint4 (x : Point4) :
    x ∈ ambientTorusLocus ↔ ∃ z : Torus4, z.toPoint4 = x := by
  constructor
  · intro hx
    exact ⟨pointToTorus4 x hx, pointToTorus4_toPoint4 x hx⟩
  · rintro ⟨z, rfl⟩
    exact z.toPoint4_mem_ambientTorusLocus

/-- Coordinatewise `D`-th power map on `ℂ⁴`. -/
def coordinatePower (D : ℕ) (z : Point4) : Point4 :=
  fun i => z i ^ D

@[simp]
theorem coordinatePower_apply (D : ℕ) (z : Point4) (i : Fin 4) :
    coordinatePower D z i = z i ^ D := rfl

theorem coordinatePower_unique (D : ℕ) (f : Point4 → Point4)
    (h : ∀ z i, f z i = z i ^ D) :
    f = coordinatePower D := by
  funext z i
  exact h z i

/-- The `n`-fold iterate of `P_D` on `ℂ⁴` raises each coordinate to `D ^ n`. -/
theorem coordinatePower_iterate_apply (D n : ℕ) (z : Point4) (i : Fin 4) :
    (coordinatePower D)^[n] z i = z i ^ (D ^ n) := by
  induction n generalizing z with
  | zero => simp
  | succ n ih =>
    calc
      (coordinatePower D)^[n.succ] z i
          = (coordinatePower D)^[n] (coordinatePower D z) i := rfl
      _ = (coordinatePower D z i) ^ (D ^ n) := ih (coordinatePower D z)
      _ = (z i ^ D) ^ (D ^ n) := rfl
      _ = z i ^ (D * D ^ n) := by rw [← pow_mul]
      _ = z i ^ (D ^ n * D) := by rw [Nat.mul_comm]
      _ = z i ^ (D ^ n.succ) := by rw [pow_succ]

theorem coordinatePower_iterate (D n : ℕ) :
    (coordinatePower D)^[n] = coordinatePower (D ^ n) := by
  funext z i
  exact coordinatePower_iterate_apply D n z i

/-- Coordinatewise `D`-th power map on the complex torus `T = (ℂˣ)⁴`. -/
def torusCoordinatePower (D : ℕ) (z : Torus4) : Torus4 :=
  fun i => z i ^ D

@[simp]
theorem torusCoordinatePower_apply (D : ℕ) (z : Torus4) (i : Fin 4) :
    torusCoordinatePower D z i = z i ^ D := rfl

@[simp]
theorem torusCoordinatePower_toPoint4 (D : ℕ) (z : Torus4) :
    (torusCoordinatePower D z).toPoint4 = coordinatePower D z.toPoint4 := by
  funext i
  simp [Torus4.toPoint4, torusCoordinatePower, coordinatePower]

/-- The `n`-fold iterate of `P_D` on `Torus4` equals `P_(D^n)`. -/
theorem torusCoordinatePower_iterate (D n : ℕ) :
    (torusCoordinatePower D)^[n] = torusCoordinatePower (D ^ n) := by
  funext z i
  induction n generalizing z with
  | zero => simp [torusCoordinatePower]
  | succ n ih =>
    calc
      (torusCoordinatePower D)^[n.succ] z i
          = (torusCoordinatePower D)^[n] (torusCoordinatePower D z) i := rfl
      _ = (torusCoordinatePower D z i) ^ (D ^ n) := ih (torusCoordinatePower D z)
      _ = (z i ^ D) ^ (D ^ n) := rfl
      _ = z i ^ (D * D ^ n) := by rw [← pow_mul]
      _ = z i ^ (D ^ n * D) := by rw [Nat.mul_comm]
      _ = z i ^ (D ^ n.succ) := by rw [pow_succ]

/-- `torusCoordinatePower D` as a monoid endomorphism of `Torus4`. -/
def torusCoordinatePowerHom (D : ℕ) : Torus4 →* Torus4 where
  toFun := torusCoordinatePower D
  map_one' := by
    funext i
    simp [torusCoordinatePower]
  map_mul' z w := by
    funext i
    simp [torusCoordinatePower, mul_pow]

@[simp]
theorem torusCoordinatePowerHom_apply (D : ℕ) (z : Torus4) :
    torusCoordinatePowerHom D z = torusCoordinatePower D z := rfl

end SelfSimilarCY
