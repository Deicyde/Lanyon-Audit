/- Appended to the pinned hyperbolic_ideal_mhd_1d.lean by check.py.
   Coordinates of directions and fluxes follow the published state order. -/
namespace FluidAudit
open hyperbolic_ideal_mhd_1d

set_option maxHeartbeats 4000000

noncomputable def J : FluxJacobian :=
  xFluxJacobianExprs ⟨0⟩ ⟨2, 1, 1⟩ ⟨1, 0, 0, 0, 1/2, 0, 0, 5/8, 0⟩

noncomputable def dot (r : StateGradient) (a : State) : Real :=
  r.d_rho * a.rho + r.d_momx * a.momx + r.d_momy * a.momy + r.d_momz * a.momz +
  r.d_Bx * a.Bx + r.d_By * a.By + r.d_Bz * a.Bz + r.d_energy * a.energy + r.d_psi * a.psi

noncomputable def act (a : State) : State :=
  ⟨dot J.flux_rho a, dot J.flux_momx a, dot J.flux_momy a, dot J.flux_momz a,
   dot J.flux_Bx a, dot J.flux_By a, dot J.flux_Bz a, dot J.flux_energy a, dot J.flux_psi a⟩

noncomputable def add (a b : State) : State :=
  ⟨a.rho+b.rho, a.momx+b.momx, a.momy+b.momy, a.momz+b.momz,
   a.Bx+b.Bx, a.By+b.By, a.Bz+b.Bz, a.energy+b.energy, a.psi+b.psi⟩

noncomputable def v : State := ⟨1, 1, 0, 0, 0, 0, 0, 1, 0⟩
noncomputable def w : State := ⟨-1, 0, 0, 0, -2, 0, 0, -1, -2⟩

/-- A nonzero eigenvector at 1 that is itself in the image of J − I. -/
theorem jordanChain : v.rho ≠ 0 ∧ act v = v ∧ act w = add w v := by
  norm_num [act, dot, J, xFluxJacobianExprs, v, w, add, State.mk.injEq]

end FluidAudit
