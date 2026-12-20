/- Appended to the full, pinned hyperbolic_maxwell_1d.lean. -/
namespace MaxwellBoundsAudit
open hyperbolic_maxwell_1d hyperbolic_maxwell_1d_hll

noncomputable def origin : Coordinates := ⟨0⟩
noncomputable def params : Parameters := ⟨2, 2, 1⟩
noncomputable def state (t : Real) : State :=
  { Ex := 2 * t, Ey := 0, Ez := 0, Bx := 0, By := 0, Bz := 0, phi := t, psi := 0 }

/-- The entire flux on this line is 4 times the state, including the six zeros. -/
theorem flux_line (t : Real) :
    xFluxExprs origin params (state t) =
    ({ flux_Ex := 8 * t, flux_Ey := 0, flux_Ez := 0, flux_Bx := 0,
       flux_By := 0, flux_Bz := 0, flux_phi := 4 * t, flux_psi := 0 } : Flux) := by
  simp [xFluxExprs, origin, params, state, Flux.mk.injEq] <;> ring_nf <;> simp

theorem hll_misses_speed :
    let s := xSpeedFamilyExprs origin origin (state 0) (state 1) params
    let w := xWaveSpeedExprs origin params (state 0)
    0 < params.c ∧ 0 ≤ params.chi ∧ params.chi ≤ params.c ∧
    0 ≤ params.gamma ∧ params.gamma ≤ params.c ∧
    (state 1).phi ≠ 0 ∧ s.speed1 = -2 ∧ s.speed2 = 2 ∧ w.mu4 = 4 ∧ s.speed2 < w.mu4 := by
  norm_num [xSpeedFamilyExprs, xWaveSpeedExprs, origin, state, params]

end MaxwellBoundsAudit
