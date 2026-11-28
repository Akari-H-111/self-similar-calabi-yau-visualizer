import SelfSimilarCY.TowerRegularity

/-!
# Calabi–Yau Holomorphic Volume Form on the Pullback Tower

* `torusHolomorphicVolume z` is the torus-invariant 4-form
  `(dz₁/z₁) ∧ (dz₂/z₂) ∧ (dz₃/z₃) ∧ (dz₄/z₄)`, and `P_D` pulls it back to `D⁴` times itself.
* The Poincaré residue of a 4-form along a hypersurface `ker L` is a 3-form on `ker L`.
  It does not depend on the choice of normal vector, and it is nonzero if the 4-form is.
* On every regular point of every level `X_n` this gives a nonvanishing 3-form, and the
  tangent map of `P_D : X_(n+1) → X_n` pulls it back to `D⁴` times itself.
-/

namespace SelfSimilarCY

open Module

/-- The torus-invariant holomorphic 4-form `∏ᵢ (dzᵢ / zᵢ)` at `z`. -/
noncomputable def torusHolomorphicVolume (z : Torus4) : AlternatingMap ℂ Point4 ℂ (Fin 4) :=
  (∏ i : Fin 4, (z i : ℂ))⁻¹ •
    (Matrix.detRowAlternating : AlternatingMap ℂ (Fin 4 → ℂ) ℂ (Fin 4))

theorem torusHolomorphicVolume_ne_zero (z : Torus4) : torusHolomorphicVolume z ≠ 0 := by
  have h : (∏ i : Fin 4, (z i : ℂ))⁻¹ ≠ 0 := inv_ne_zero z.toPoint4_prod_ne_zero
  have hdet : (Matrix.detRowAlternating : AlternatingMap ℂ (Fin 4 → ℂ) ℂ (Fin 4)) ≠ 0 := by
    intro h0
    have h1 : Matrix.det (1 : Matrix (Fin 4) (Fin 4) ℂ) = 0 :=
      DFunLike.congr_fun h0 (Matrix.of fun i j => if i = j then (1 : ℂ) else 0)
    simp at h1
  exact smul_ne_zero h hdet

theorem smul_compLinearMap' (c : ℂ) (f : AlternatingMap ℂ Point4 ℂ (Fin 4)) (g : Point4 →ₗ[ℂ] Point4) :
    (c • f).compLinearMap g = c • f.compLinearMap g := rfl

/-- Composing an alternating top form with a linear map multiplies it by the determinant. -/
theorem detRowAlternating_compLinearMap (A : Point4 →ₗ[ℂ] Point4) :
    (Matrix.detRowAlternating : AlternatingMap ℂ (Fin 4 → ℂ) ℂ (Fin 4)).compLinearMap A =
      LinearMap.det A • Matrix.detRowAlternating := by
  set e := Pi.basisFun ℂ (Fin 4)
  rw [← Pi.basisFun_det]
  have h := AlternatingMap.eq_smul_basis_det e (e.det.compLinearMap A)
  rw [h]
  have h2 : (e.det.compLinearMap A) e = LinearMap.det A := by
    change e.det (A ∘ e) = _
    rw [Module.Basis.det_comp, Module.Basis.det_self, mul_one]
  rw [h2]

theorem pullback_torusHolomorphicVolume (D : ℕ) (z : Torus4) :
    (torusHolomorphicVolume (torusCoordinatePower D z)).compLinearMap
        (coordinatePowerDifferential D z.toPoint4).toLinearMap =
      (D : ℂ) ^ 4 • torusHolomorphicVolume z := by
  unfold torusHolomorphicVolume
  rw [smul_compLinearMap', detRowAlternating_compLinearMap,
    det_coordinatePowerDifferential, smul_smul, smul_smul]
  rcases Nat.eq_zero_or_pos D with rfl | hD
  · simp
  · have h2 : ∏ i : Fin 4, (z i : ℂ) ≠ 0 := z.toPoint4_prod_ne_zero
    have hp : ∏ i : Fin 4, ((torusCoordinatePower D z i : ℂˣ) : ℂ) = (∏ i : Fin 4, (z i : ℂ)) ^ D := by
      simp [torusCoordinatePower, Finset.prod_pow]
    have hq : ∏ i : Fin 4, z.toPoint4 i ^ (D - 1) = (∏ i : Fin 4, (z i : ℂ)) ^ (D - 1) := by
      simp [Finset.prod_pow]
    rw [hp, hq]
    obtain ⟨k, rfl⟩ : ∃ k, D = k + 1 := ⟨D - 1, (Nat.succ_pred_eq_of_pos hD).symm⟩
    simp only [Nat.add_sub_cancel]
    congr 1
    rw [pow_succ]
    field_simp

theorem torusHolomorphicVolume_smul_invariant (z a : Torus4) :
    (torusHolomorphicVolume (a * z)).compLinearMap
        (LinearMap.pi fun i => (a i : ℂ) • LinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i) =
      torusHolomorphicVolume z := by
  unfold torusHolomorphicVolume
  rw [smul_compLinearMap', detRowAlternating_compLinearMap]
  have hdet : LinearMap.det (LinearMap.pi fun i =>
      (a i : ℂ) • LinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i) = ∏ i, (a i : ℂ) := by
    have hmat : LinearMap.toMatrix (Pi.basisFun ℂ (Fin 4)) (Pi.basisFun ℂ (Fin 4))
        (LinearMap.pi fun i => (a i : ℂ) • LinearMap.proj (R := ℂ)
          (φ := fun _ : Fin 4 => ℂ) i) = Matrix.diagonal (fun i => (a i : ℂ)) := by
      ext i j
      simp [Matrix.diagonal_apply, Pi.single_apply]
    rw [← LinearMap.det_toMatrix (Pi.basisFun ℂ (Fin 4)), hmat, Matrix.det_diagonal]
  rw [hdet, smul_smul]
  have : ∏ i : Fin 4, ((a * z) i : ℂ) = (∏ i, (a i : ℂ)) * ∏ i, (z i : ℂ) := by
    rw [← Finset.prod_mul_distrib]; simp
  rw [this, mul_inv, mul_comm (∏ i, (a i : ℂ))⁻¹, mul_assoc,
    inv_mul_cancel₀ (Finset.prod_ne_zero_iff.mpr fun i _ => (a i).ne_zero), mul_one]

/-- The Poincaré residue of `Ω` along `ker L` with respect to the normal vector `n_vec`. -/
noncomputable def poincareResidueAt (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    (L : Point4 →ₗ[ℂ] ℂ) (n_vec : Point4) : AlternatingMap ℂ (LinearMap.ker L) ℂ (Fin 3) :=
  (Ω.curryLeft n_vec).compLinearMap (LinearMap.ker L).subtype

theorem poincareResidueAt_apply (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    (L : Point4 →ₗ[ℂ] ℂ) (n_vec : Point4) (v : Fin 3 → LinearMap.ker L) :
    poincareResidueAt Ω L n_vec v = Ω (Fin.cons n_vec (fun j => (v j : Point4))) := rfl

theorem finrank_ker_of_surjective {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) :
    finrank ℂ (LinearMap.ker L) = 3 := by
  have h := LinearMap.finrank_range_add_finrank_ker L
  rw [LinearMap.range_eq_top.mpr hL, finrank_top, finrank_self, finrank_fin_fun] at h
  omega

/-- Any 4-form vanishes on four vectors of a 3-dimensional hyperplane. -/
theorem apply_eq_zero_of_mem_ker (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) (u : Fin 4 → Point4)
    (hu : ∀ i, u i ∈ LinearMap.ker L) : Ω u = 0 := by
  have h : Ω.compLinearMap (LinearMap.ker L).subtype (fun i => ⟨u i, hu i⟩) = 0 := by
    apply AlternatingMap.map_linearDependent
    intro hli
    have := hli.fintype_card_le_finrank
    rw [finrank_ker_of_surjective hL] at this
    simp at this
  simpa using h

theorem poincareResidueAt_eq_of_apply_one (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) {n₁ n₂ : Point4}
    (h₁ : L n₁ = 1) (h₂ : L n₂ = 1) :
    poincareResidueAt Ω L n₁ = poincareResidueAt Ω L n₂ := by
  ext v
  have hk : n₁ - n₂ ∈ LinearMap.ker L := by simp [h₁, h₂]
  have h0 : Ω (Fin.cons (n₁ - n₂) (fun j => (v j : Point4))) = 0 := by
    apply apply_eq_zero_of_mem_ker Ω hL
    intro i
    refine Fin.cases ?_ (fun j => ?_) i
    · simpa using hk
    · simp
  have h0' : (Ω.curryLeft n₁ - Ω.curryLeft n₂) (fun j => (v j : Point4)) = 0 := by
    rw [← map_sub]
    exact h0
  exact sub_eq_zero.mp h0'

/-- The canonical residue form on `ker L`, using the normal vector `Classical.choose (hL 1)`. -/
noncomputable def poincareResidueForm (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) :
    AlternatingMap ℂ (LinearMap.ker L) ℂ (Fin 3) :=
  poincareResidueAt Ω L (Classical.choose (hL 1))

theorem poincareResidueForm_eq_of_apply_one (Ω : AlternatingMap ℂ Point4 ℂ (Fin 4))
    {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) {n_vec : Point4} (h : L n_vec = 1) :
    poincareResidueForm Ω hL = poincareResidueAt Ω L n_vec :=
  poincareResidueAt_eq_of_apply_one Ω hL (Classical.choose_spec (hL 1)) h

theorem poincareResidueForm_ne_zero {Ω : AlternatingMap ℂ Point4 ℂ (Fin 4)} (hΩ : Ω ≠ 0)
    {L : Point4 →ₗ[ℂ] ℂ} (hL : Function.Surjective L) : poincareResidueForm Ω hL ≠ 0 := by
  obtain ⟨n, hn⟩ := hL 1
  rw [poincareResidueForm_eq_of_apply_one Ω hL hn]
  let e : Basis (Fin 3) ℂ (LinearMap.ker L) :=
    Module.finBasisOfFinrankEq ℂ _ (finrank_ker_of_surjective hL)
  have hli : LinearIndependent ℂ (Fin.cons n (fun j => (e j : Point4)) : Fin 4 → Point4) := by
    rw [linearIndependent_finCons]
    refine ⟨e.linearIndependent.map' (LinearMap.ker L).subtype (Submodule.ker_subtype _), ?_⟩
    intro hmem
    have hsp : Submodule.span ℂ (Set.range fun j => (e j : Point4)) ≤ LinearMap.ker L := by
      rw [Submodule.span_le]
      rintro _ ⟨j, rfl⟩
      exact (e j).2
    have := hsp hmem
    simp [hn] at this
  let b : Basis (Fin 4) ℂ Point4 :=
    basisOfLinearIndependentOfCardEqFinrank hli (by simp)
  have hb : (b : Fin 4 → Point4) = Fin.cons n (fun j => (e j : Point4)) := by
    simp [b]
  have := (AlternatingMap.map_basis_ne_zero_iff b Ω).mpr hΩ
  rw [hb] at this
  intro h0
  exact this (by simpa [poincareResidueAt_apply] using DFunLike.congr_fun h0 (fun j => e j))

/-- The Calabi–Yau holomorphic 3-form on `T_z X_n = ker(df_(D^n)|_z)`: the Poincaré residue of
the torus volume form. -/
noncomputable def towerCalabiYauForm {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n) (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    AlternatingMap ℂ (LinearMap.ker (stationaryTotalDifferential D κ n z).toLinearMap) ℂ
      (Fin 3) :=
  poincareResidueForm (torusHolomorphicVolume z)
    (L := (stationaryTotalDifferential D κ n z).toLinearMap)
    (stationaryTotalDifferential_surjective_on_tower hD hz hreg)

theorem towerCalabiYauForm_ne_zero {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hz : z ∈ concreteLevel D κ lambda n) (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    towerCalabiYauForm hD hz hreg ≠ 0 :=
  poincareResidueForm_ne_zero (torusHolomorphicVolume_ne_zero z) _

/-- The tangent map `T_z X_(n+1) → T_(P_D z) X_n` induced by `dP_D|_z`. -/
noncomputable def towerStepTangentMap (D : ℕ) (κ : ℂ) (n : ℕ) (z : Torus4) :
    LinearMap.ker (stationaryTotalDifferential D κ (n + 1) z).toLinearMap →ₗ[ℂ]
      LinearMap.ker (stationaryTotalDifferential D κ n (torusCoordinatePower D z)).toLinearMap :=
  (coordinatePowerDifferential D z.toPoint4).toLinearMap.restrict fun v hv => by
    rw [LinearMap.mem_ker] at hv ⊢
    rw [stationaryTotalDifferential_succ] at hv
    simpa using hv

@[simp]
theorem towerStepTangentMap_apply (D : ℕ) (κ : ℂ) (n : ℕ) (z : Torus4)
    (v : LinearMap.ker (stationaryTotalDifferential D κ (n + 1) z).toLinearMap) :
    (towerStepTangentMap D κ n z v : Point4) = coordinatePowerDifferential D z.toPoint4 v := rfl

theorem towerCalabiYauForm_pullback {D : ℕ} (hD : 0 < D) {κ lambda : ℂ} {n : ℕ} {z : Torus4}
    (hzn : torusCoordinatePower D z ∈ concreteLevel D κ lambda n)
    (hzn1 : z ∈ concreteLevel D κ lambda (n + 1))
    (hreg : κ = 0 ∨ lambda ^ 5 ≠ (5 : ℂ) ^ 5 * κ) :
    (towerCalabiYauForm hD hzn hreg).compLinearMap (towerStepTangentMap D κ n z) =
      (D : ℂ) ^ 4 • towerCalabiYauForm hD hzn1 hreg := by
  have hs1 := stationaryTotalDifferential_surjective_on_tower hD hzn1 hreg
  obtain ⟨n₁, hn₁⟩ := hs1 1
  set A := (coordinatePowerDifferential D z.toPoint4).toLinearMap with hA
  have hn₀ : (stationaryTotalDifferential D κ n (torusCoordinatePower D z)).toLinearMap (A n₁) =
      1 := by
    have := stationaryTotalDifferential_succ D κ n z
    rw [← hn₁, this]
    rfl
  unfold towerCalabiYauForm
  rw [poincareResidueForm_eq_of_apply_one _ _ hn₀, poincareResidueForm_eq_of_apply_one _ _ hn₁]
  ext v
  have key := congrArg (fun f => f (Fin.cons n₁ (fun j => (v j : Point4))))
    (pullback_torusHolomorphicVolume D z)
  simp only [AlternatingMap.compLinearMap_apply, AlternatingMap.smul_apply] at key
  simp only [AlternatingMap.compLinearMap_apply, AlternatingMap.smul_apply,
    poincareResidueAt_apply, towerStepTangentMap_apply]
  rw [← key]
  congr 1
  funext i
  refine Fin.cases ?_ (fun j => ?_) i <;> simp [hA]

end SelfSimilarCY
