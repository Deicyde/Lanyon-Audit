/- Appended to the full pinned es_vlasov_1x1v_dg_p1.lean by check.py. -/
namespace VlasovAudit
open es_vlasov_1x1v es_vlasov_1x1v_p1_modal_dg

noncomputable def point : Coordinates := ⟨0, 1⟩
noncomputable def params : Parameters := ⟨1, 1⟩

/-- The face reconstructions give f = 2 + ξ and Ex = 1. -/
noncomputable def modal : ModalState := {
  dg_state_f_0 := 2, dg_state_f_1 := 1, dg_state_f_2 := 0, dg_state_f_3 := 0,
  dg_state_Ex_0 := 1, dg_state_Ex_1 := 0, dg_state_Ex_2 := 0, dg_state_Ex_3 := 0
}

noncomputable def published : Real :=
  (vxVolumeIntegralExprs point params modal).dg_volume_integral_f_3

noncomputable def fluxAt (x : Real) : Real :=
  (vxFluxExprs point params ⟨2 + x, 1⟩).flux_f

/-- ∂η(ξ η) = ξ. Two η nodes contribute the same value at each ξ node. -/
noncomputable def gauss : Real :=
  let a := 1 / Real.sqrt 3
  2 * (a * fluxAt a + (-a) * fluxAt (-a))

theorem mixedMode : published = 0 ∧ gauss = 4 / 3 ∧ published ≠ gauss := by
  have hp : published = 0 := by
    norm_num [published, point, params, modal, vxVolumeIntegralExprs] <;> ring
  have hg : gauss = 4 / 3 := by
    calc
      gauss = 4 * (1 / Real.sqrt 3) ^ 2 := by
        simp only [gauss, fluxAt, point, params, vxFluxExprs, one_mul, mul_one, div_one]
        ring
      _ = 4 / 3 := by
        rw [div_pow, Real.sq_sqrt (by norm_num : (0 : Real) ≤ 3)]
        norm_num
  exact ⟨hp, hg, by rw [hp, hg]; norm_num⟩

/-- Separately, the augmented (f, Ex) Jacobian at zero field is defective.
    Here the field is an independent state coordinate. -/
noncomputable def jac : FluxJacobian := vxFluxJacobianExprs point params ⟨1, 0⟩

theorem eigenvectorsLieOnOneAxis (r x y : Real)
    (h₁ : jac.flux_f.d_f * x + jac.flux_f.d_Ex * y = r * x)
    (h₂ : jac.flux_Ex.d_f * x + jac.flux_Ex.d_Ex * y = r * y) : y = 0 := by
  have h : y = r * x := by
    simpa [jac, point, params, vxFluxJacobianExprs] using h₁
  have hz : r * y = 0 := by
    simpa only [jac, point, params, vxFluxJacobianExprs, zero_mul, zero_add] using h₂.symm
  rcases mul_eq_zero.mp hz with hr | hy
  · rw [hr, zero_mul] at h
    exact h
  · exact hy

end VlasovAudit
