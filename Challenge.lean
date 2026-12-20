import LanyonStatement

/-!
# Counterexample to Lanyon's xVolumeIntegralLinearityPreservation

Original statement, including all twelve equalities
https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7498

`PublishedClaim` quantifies the original statement over C, U and P.
Run `python3 check_source.py` to compare it with the pinned source.
-/

namespace gr_hyperbolic_maxwell_2d_p2_modal_dg
open gr_hyperbolic_maxwell_2d

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 8000 in
theorem counterexample : ¬ PublishedClaim := by
  intro h
  let C : Coordinates := { x := 0, y := 0 }
  let U : State := {
    Dx := 0, Dy := 0, Dz := 1,
    Bx := 0, By := 0, Bz := 0,
    phi := 0, psi := 0, alpha := 1,
    beta_x := 1/2, beta_y := 0, beta_z := 0
  }
  let P : Parameters := { c := 1, chi := 1/2, gamma := 1/2 }
  -- The claim itself constructs the constant modal state from U.
  -- Take equality 3 of 12 (upstream line 7489).
  have dz := (h C U P).2.2.1
  -- The volume term is 2, while four times the flux is -2.
  norm_num [C, U, P, xVolumeIntegralExprs, xFluxExprs] at dz

#print axioms counterexample

end gr_hyperbolic_maxwell_2d_p2_modal_dg
