import LanyonStatement

/-!
# Counterexamples to Lanyon's x and y volume identities

Original xVolumeIntegralLinearityPreservation and yVolumeIntegralLinearityPreservation
https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7670

Each proof refutes one of the full statements by projecting a different equality.
The statements themselves construct the constant modal state from the input.
Run `python3 check_source.py` to compare both statements with the pinned source.
-/

namespace gr_hyperbolic_maxwell_2d_p2_modal_dg
open gr_hyperbolic_maxwell_2d

set_option maxHeartbeats 8000000
set_option maxRecDepth 8000

private noncomputable def origin : Coordinates := { x := 0, y := 0 }
private noncomputable def params : Parameters := { c := 1, chi := 1/2, gamma := 1/2 }

private noncomputable def inputDz : State := {
  Dx := 0, Dy := 0, Dz := 1, Bx := 0, By := 0, Bz := 0,
  phi := 0, psi := 0, alpha := 1, beta_x := 1/2, beta_y := 0, beta_z := 0
}

private noncomputable def inputBy : State := {
  Dx := 0, Dy := 0, Dz := 0, Bx := 0, By := 1, Bz := 0,
  phi := 0, psi := 0, alpha := 1, beta_x := 1/2, beta_y := 0, beta_z := 0
}

private noncomputable def inputBz : State := {
  Dx := 0, Dy := 0, Dz := 0, Bx := 0, By := 0, Bz := 1,
  phi := 0, psi := 0, alpha := 1, beta_x := 0, beta_y := 1/2, beta_z := 0
}

-- x, equality 3, upstream line 7489. Dz would require 2 = -2.
theorem counterexample : ¬ PublishedXClaim := by
  intro h
  have dz := (h origin inputDz params).2.2.1
  norm_num [origin, inputDz, params, xVolumeIntegralExprs, xFluxExprs] at dz

-- x, equality 5, upstream line 7491. By would require 2 = -2.
theorem counterexampleXBy : ¬ PublishedXClaim := by
  intro h
  have hBy := (h origin inputBy params).2.2.2.2.1
  norm_num [origin, inputBy, params, xVolumeIntegralExprs, xFluxExprs] at hBy

-- x, equality 7, upstream line 7493. phi would require -1 = 1.
theorem counterexampleXPhi : ¬ PublishedXClaim := by
  intro h
  have hPhi := (h origin inputBz params).2.2.2.2.2.2.1
  norm_num [origin, inputBz, params, xVolumeIntegralExprs, xFluxExprs] at hPhi

-- y, equality 4, upstream line 7639. Bx would require -2 = 2.
theorem counterexampleYBx : ¬ PublishedYClaim := by
  intro h
  have hBx := (h origin inputBy params).2.2.2.1
  norm_num [origin, inputBy, params, yVolumeIntegralExprs, yFluxExprs] at hBx

-- y, equality 6, upstream line 7641. Bz would require 2 = -2.
theorem counterexampleYBz : ¬ PublishedYClaim := by
  intro h
  have hBz := (h origin inputBz params).2.2.2.2.2.1
  norm_num [origin, inputBz, params, yVolumeIntegralExprs, yFluxExprs] at hBz

-- y, equality 8, upstream line 7643. psi would require -1 = 1.
theorem counterexampleYPsi : ¬ PublishedYClaim := by
  intro h
  have hPsi := (h origin inputDz params).2.2.2.2.2.2.2.1
  norm_num [origin, inputDz, params, yVolumeIntegralExprs, yFluxExprs] at hPsi

#print axioms counterexample
#print axioms counterexampleXBy
#print axioms counterexampleXPhi
#print axioms counterexampleYBx
#print axioms counterexampleYBz
#print axioms counterexampleYPsi

end gr_hyperbolic_maxwell_2d_p2_modal_dg
