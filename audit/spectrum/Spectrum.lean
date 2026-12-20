/- Appended to Lanyon's unmodified gr_hyperbolic_maxwell_1d.lean by check_spectrum.py. -/
namespace SpectrumAudit
open gr_hyperbolic_maxwell_1d

noncomputable def point : Coordinates := ⟨0⟩
noncomputable def parameters : Parameters := ⟨1, 1, 1⟩

/-- The state at t = 0 is the base state. The two varying coordinates are Dx and phi. -/
noncomputable def state (t : Real) : State :=
  { Dx := 2 * t, Dy := 0, Dz := 0, Bx := 0, By := 0, Bz := 0,
    phi := t, psi := 0, alpha := 1 / 4, beta_x := 0, beta_y := 0, beta_z := 0 }

noncomputable def direction : State := { state 1 with alpha := 0 }

/-- Dot product in the published order of the twelve state coordinates. -/
noncomputable def dot (r : StateGradient) (v : State) : Real :=
  r.d_Dx * v.Dx + r.d_Dy * v.Dy + r.d_Dz * v.Dz +
  r.d_Bx * v.Bx + r.d_By * v.By + r.d_Bz * v.Bz +
  r.d_phi * v.phi + r.d_psi * v.psi + r.d_alpha * v.alpha +
  r.d_beta_x * v.beta_x + r.d_beta_y * v.beta_y + r.d_beta_z * v.beta_z

noncomputable def action (J : FluxJacobian) (v : State) : Flux :=
  { flux_Dx := dot J.flux_Dx v, flux_Dy := dot J.flux_Dy v, flux_Dz := dot J.flux_Dz v,
    flux_Bx := dot J.flux_Bx v, flux_By := dot J.flux_By v, flux_Bz := dot J.flux_Bz v,
    flux_phi := dot J.flux_phi v, flux_psi := dot J.flux_psi v, flux_alpha := dot J.flux_alpha v,
    flux_beta_x := dot J.flux_beta_x v, flux_beta_y := dot J.flux_beta_y v,
    flux_beta_z := dot J.flux_beta_z v }

/-- Identify state and flux coordinates by matching their names. -/
noncomputable def scaled (a : Real) (v : State) : Flux :=
  { flux_Dx := a * v.Dx, flux_Dy := a * v.Dy, flux_Dz := a * v.Dz,
    flux_Bx := a * v.Bx, flux_By := a * v.By, flux_Bz := a * v.Bz,
    flux_phi := a * v.phi, flux_psi := a * v.psi, flux_alpha := a * v.alpha,
    flux_beta_x := a * v.beta_x, flux_beta_y := a * v.beta_y, flux_beta_z := a * v.beta_z }

/-- One nonzero coordinate certifies that the direction is nonzero. Compare every row. -/
theorem eigenpair :
    direction.phi ≠ 0 ∧
    action (xFluxJacobianExprs point parameters (state 0)) direction = scaled (1 / 2) direction := by
  norm_num [action, dot, xFluxJacobianExprs, point, parameters, direction, state, scaled,
    Flux.mk.injEq]

/-- On this entire line the original flux is exactly t/2 times the direction. -/
theorem fluxAlongLine (t : Real) :
    xFluxExprs point parameters (state t) = scaled (t / 2) direction := by
  simp [xFluxExprs, point, parameters, state, scaled, direction, Flux.mk.injEq]
  <;> ring_nf <;> simp

noncomputable def speeds : List Real :=
  let w := xWaveSpeedExprs point parameters (state 0)
  [w.mu1, w.mu2, w.mu3, w.mu4, w.mu5, w.mu6, w.mu7, w.mu8, w.mu9, w.mu10, w.mu11, w.mu12]

noncomputable def listedEigenvalues : List Real :=
  let e := xFluxJacobianEigenExprs point parameters (state 0)
  [e.lambda1, e.lambda2, e.lambda3, e.lambda4, e.lambda5, e.lambda6,
   e.lambda7, e.lambda8, e.lambda9, e.lambda10, e.lambda11, e.lambda12]

theorem tables :
    speeds = listedEigenvalues ∧
    speeds.map abs = [1/4, 1/4, 1/4, 1/4, 1/4, 1/4, 1/4, 1/4, 0, 0, 0, 0] := by
  norm_num [speeds, listedEigenvalues, xWaveSpeedExprs, xFluxJacobianEigenExprs,
    point, parameters, state]

theorem allSpeedsTooSmall : ∀ s ∈ speeds, |s| < (1 / 2 : Real) := by
  intro s hs
  have h : |s| ∈ speeds.map abs := List.mem_map.mpr ⟨s, hs, rfl⟩
  rw [tables.2] at h
  simp only [List.mem_cons, List.not_mem_nil, or_false, or_self, or_self_left] at h
  rcases h with h | h <;> rw [h] <;> norm_num

end SpectrumAudit
