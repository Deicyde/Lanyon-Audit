/- This proof artifact has been transpiled from the output of Lanyon's internal symbolic theorem-prover, 
which implements the axioms of IEEE-754 floating-point arithmetic as detailed in https://arxiv.org/abs/2503.13877. -/

import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.Order.Group.Unbundled.Abs
import Mathlib.Algebra.Order.Monoid.Unbundled.MinMax
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.SpecialFunctions.Pow.Real

set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false
set_option maxHeartbeats 1000000
set_option maxRecDepth 8000

namespace gr_hyperbolic_maxwell_2d

structure Coordinates where
  x : Real
  y : Real

structure State where
  Dx : Real
  Dy : Real
  Dz : Real
  Bx : Real
  By : Real
  Bz : Real
  phi : Real
  psi : Real
  alpha : Real
  beta_x : Real
  beta_y : Real
  beta_z : Real

structure Parameters where
  c : Real
  chi : Real
  gamma : Real

structure Flux where
  flux_Dx : Real
  flux_Dy : Real
  flux_Dz : Real
  flux_Bx : Real
  flux_By : Real
  flux_Bz : Real
  flux_phi : Real
  flux_psi : Real
  flux_alpha : Real
  flux_beta_x : Real
  flux_beta_y : Real
  flux_beta_z : Real

structure Fluxes2D where
  xFlux : Flux
  yFlux : Flux

noncomputable def xFluxExprs (C : Coordinates) (P : Parameters) (U : State) : Flux :=
  let x := C.x
  let y := C.y
  let c := P.c
  let chi := P.chi
  let gamma := P.gamma
  let Dx := U.Dx
  let Dy := U.Dy
  let Dz := U.Dz
  let Bx := U.Bx
  let By := U.By
  let Bz := U.Bz
  let phi := U.phi
  let psi := U.psi
  let alpha := U.alpha
  let beta_x := U.beta_x
  let beta_y := U.beta_y
  let beta_z := U.beta_z
  let expr1 := (c * c)
  let expr2 := (expr1 * (chi * phi))
  let expr3 := (expr1 * ((alpha * Bz) - ((beta_x * Dy) - (beta_y * Dx))))
  let expr4 := ((alpha * By) + ((beta_x * Dz) - (beta_z * Dx)))
  let expr5 := (gamma * psi)
  let expr6 := ((alpha * Dz) + ((beta_x * By) - (beta_y * Bx)))
  let expr7 := ((alpha * Dy) - ((beta_x * Bz) - (beta_z * Bx)))
  let expr8 := ((alpha * Dx) + ((beta_y * Bz) - (beta_z * By)))
  let expr9 := ((alpha * Bx) - ((beta_y * Dz) - (beta_z * Dy)))
  {
    flux_Dx := expr2
    flux_Dy := expr3
    flux_Dz := (-((expr1 * expr4)))
    flux_Bx := expr5
    flux_By := (-(expr6))
    flux_Bz := expr7
    flux_phi := (chi * expr8)
    flux_psi := (expr1 * (gamma * expr9))
    flux_alpha := 0
    flux_beta_x := 0
    flux_beta_y := 0
    flux_beta_z := 0
  }

noncomputable def yFluxExprs (C : Coordinates) (P : Parameters) (U : State) : Flux :=
  let x := C.x
  let y := C.y
  let c := P.c
  let chi := P.chi
  let gamma := P.gamma
  let Dx := U.Dx
  let Dy := U.Dy
  let Dz := U.Dz
  let Bx := U.Bx
  let By := U.By
  let Bz := U.Bz
  let phi := U.phi
  let psi := U.psi
  let alpha := U.alpha
  let beta_x := U.beta_x
  let beta_y := U.beta_y
  let beta_z := U.beta_z
  let expr1 := (c * c)
  let expr2 := (expr1 * (chi * phi))
  let expr3 := (expr1 * ((alpha * Bz) - ((beta_x * Dy) - (beta_y * Dx))))
  let expr4 := ((alpha * By) + ((beta_x * Dz) - (beta_z * Dx)))
  let expr5 := (gamma * psi)
  let expr6 := ((alpha * Dz) + ((beta_x * By) - (beta_y * Bx)))
  let expr7 := ((alpha * Dy) - ((beta_x * Bz) - (beta_z * Bx)))
  let expr8 := ((alpha * Dx) + ((beta_y * Bz) - (beta_z * By)))
  let expr9 := ((alpha * Bx) - ((beta_y * Dz) - (beta_z * Dy)))
  {
    flux_Dx := (-(expr3))
    flux_Dy := expr2
    flux_Dz := (expr1 * expr9)
    flux_Bx := expr6
    flux_By := expr5
    flux_Bz := (-(expr8))
    flux_phi := (chi * expr7)
    flux_psi := (expr1 * (gamma * expr4))
    flux_alpha := 0
    flux_beta_x := 0
    flux_beta_y := 0
    flux_beta_z := 0
  }

end gr_hyperbolic_maxwell_2d

namespace gr_hyperbolic_maxwell_2d_p2_modal_dg

open gr_hyperbolic_maxwell_2d

structure ModalState where
  dg_state_Dx_0 : Real
  dg_state_Dx_1 : Real
  dg_state_Dx_2 : Real
  dg_state_Dx_3 : Real
  dg_state_Dx_4 : Real
  dg_state_Dx_5 : Real
  dg_state_Dx_6 : Real
  dg_state_Dx_7 : Real
  dg_state_Dx_8 : Real
  dg_state_Dy_0 : Real
  dg_state_Dy_1 : Real
  dg_state_Dy_2 : Real
  dg_state_Dy_3 : Real
  dg_state_Dy_4 : Real
  dg_state_Dy_5 : Real
  dg_state_Dy_6 : Real
  dg_state_Dy_7 : Real
  dg_state_Dy_8 : Real
  dg_state_Dz_0 : Real
  dg_state_Dz_1 : Real
  dg_state_Dz_2 : Real
  dg_state_Dz_3 : Real
  dg_state_Dz_4 : Real
  dg_state_Dz_5 : Real
  dg_state_Dz_6 : Real
  dg_state_Dz_7 : Real
  dg_state_Dz_8 : Real
  dg_state_Bx_0 : Real
  dg_state_Bx_1 : Real
  dg_state_Bx_2 : Real
  dg_state_Bx_3 : Real
  dg_state_Bx_4 : Real
  dg_state_Bx_5 : Real
  dg_state_Bx_6 : Real
  dg_state_Bx_7 : Real
  dg_state_Bx_8 : Real
  dg_state_By_0 : Real
  dg_state_By_1 : Real
  dg_state_By_2 : Real
  dg_state_By_3 : Real
  dg_state_By_4 : Real
  dg_state_By_5 : Real
  dg_state_By_6 : Real
  dg_state_By_7 : Real
  dg_state_By_8 : Real
  dg_state_Bz_0 : Real
  dg_state_Bz_1 : Real
  dg_state_Bz_2 : Real
  dg_state_Bz_3 : Real
  dg_state_Bz_4 : Real
  dg_state_Bz_5 : Real
  dg_state_Bz_6 : Real
  dg_state_Bz_7 : Real
  dg_state_Bz_8 : Real
  dg_state_phi_0 : Real
  dg_state_phi_1 : Real
  dg_state_phi_2 : Real
  dg_state_phi_3 : Real
  dg_state_phi_4 : Real
  dg_state_phi_5 : Real
  dg_state_phi_6 : Real
  dg_state_phi_7 : Real
  dg_state_phi_8 : Real
  dg_state_psi_0 : Real
  dg_state_psi_1 : Real
  dg_state_psi_2 : Real
  dg_state_psi_3 : Real
  dg_state_psi_4 : Real
  dg_state_psi_5 : Real
  dg_state_psi_6 : Real
  dg_state_psi_7 : Real
  dg_state_psi_8 : Real
  dg_state_alpha_0 : Real
  dg_state_alpha_1 : Real
  dg_state_alpha_2 : Real
  dg_state_alpha_3 : Real
  dg_state_alpha_4 : Real
  dg_state_alpha_5 : Real
  dg_state_alpha_6 : Real
  dg_state_alpha_7 : Real
  dg_state_alpha_8 : Real
  dg_state_beta_x_0 : Real
  dg_state_beta_x_1 : Real
  dg_state_beta_x_2 : Real
  dg_state_beta_x_3 : Real
  dg_state_beta_x_4 : Real
  dg_state_beta_x_5 : Real
  dg_state_beta_x_6 : Real
  dg_state_beta_x_7 : Real
  dg_state_beta_x_8 : Real
  dg_state_beta_y_0 : Real
  dg_state_beta_y_1 : Real
  dg_state_beta_y_2 : Real
  dg_state_beta_y_3 : Real
  dg_state_beta_y_4 : Real
  dg_state_beta_y_5 : Real
  dg_state_beta_y_6 : Real
  dg_state_beta_y_7 : Real
  dg_state_beta_y_8 : Real
  dg_state_beta_z_0 : Real
  dg_state_beta_z_1 : Real
  dg_state_beta_z_2 : Real
  dg_state_beta_z_3 : Real
  dg_state_beta_z_4 : Real
  dg_state_beta_z_5 : Real
  dg_state_beta_z_6 : Real
  dg_state_beta_z_7 : Real
  dg_state_beta_z_8 : Real

structure VolumeIntegral where
  dg_volume_integral_Dx_0 : Real
  dg_volume_integral_Dx_1 : Real
  dg_volume_integral_Dx_2 : Real
  dg_volume_integral_Dx_3 : Real
  dg_volume_integral_Dx_4 : Real
  dg_volume_integral_Dx_5 : Real
  dg_volume_integral_Dx_6 : Real
  dg_volume_integral_Dx_7 : Real
  dg_volume_integral_Dx_8 : Real
  dg_volume_integral_Dy_0 : Real
  dg_volume_integral_Dy_1 : Real
  dg_volume_integral_Dy_2 : Real
  dg_volume_integral_Dy_3 : Real
  dg_volume_integral_Dy_4 : Real
  dg_volume_integral_Dy_5 : Real
  dg_volume_integral_Dy_6 : Real
  dg_volume_integral_Dy_7 : Real
  dg_volume_integral_Dy_8 : Real
  dg_volume_integral_Dz_0 : Real
  dg_volume_integral_Dz_1 : Real
  dg_volume_integral_Dz_2 : Real
  dg_volume_integral_Dz_3 : Real
  dg_volume_integral_Dz_4 : Real
  dg_volume_integral_Dz_5 : Real
  dg_volume_integral_Dz_6 : Real
  dg_volume_integral_Dz_7 : Real
  dg_volume_integral_Dz_8 : Real
  dg_volume_integral_Bx_0 : Real
  dg_volume_integral_Bx_1 : Real
  dg_volume_integral_Bx_2 : Real
  dg_volume_integral_Bx_3 : Real
  dg_volume_integral_Bx_4 : Real
  dg_volume_integral_Bx_5 : Real
  dg_volume_integral_Bx_6 : Real
  dg_volume_integral_Bx_7 : Real
  dg_volume_integral_Bx_8 : Real
  dg_volume_integral_By_0 : Real
  dg_volume_integral_By_1 : Real
  dg_volume_integral_By_2 : Real
  dg_volume_integral_By_3 : Real
  dg_volume_integral_By_4 : Real
  dg_volume_integral_By_5 : Real
  dg_volume_integral_By_6 : Real
  dg_volume_integral_By_7 : Real
  dg_volume_integral_By_8 : Real
  dg_volume_integral_Bz_0 : Real
  dg_volume_integral_Bz_1 : Real
  dg_volume_integral_Bz_2 : Real
  dg_volume_integral_Bz_3 : Real
  dg_volume_integral_Bz_4 : Real
  dg_volume_integral_Bz_5 : Real
  dg_volume_integral_Bz_6 : Real
  dg_volume_integral_Bz_7 : Real
  dg_volume_integral_Bz_8 : Real
  dg_volume_integral_phi_0 : Real
  dg_volume_integral_phi_1 : Real
  dg_volume_integral_phi_2 : Real
  dg_volume_integral_phi_3 : Real
  dg_volume_integral_phi_4 : Real
  dg_volume_integral_phi_5 : Real
  dg_volume_integral_phi_6 : Real
  dg_volume_integral_phi_7 : Real
  dg_volume_integral_phi_8 : Real
  dg_volume_integral_psi_0 : Real
  dg_volume_integral_psi_1 : Real
  dg_volume_integral_psi_2 : Real
  dg_volume_integral_psi_3 : Real
  dg_volume_integral_psi_4 : Real
  dg_volume_integral_psi_5 : Real
  dg_volume_integral_psi_6 : Real
  dg_volume_integral_psi_7 : Real
  dg_volume_integral_psi_8 : Real
  dg_volume_integral_alpha_0 : Real
  dg_volume_integral_alpha_1 : Real
  dg_volume_integral_alpha_2 : Real
  dg_volume_integral_alpha_3 : Real
  dg_volume_integral_alpha_4 : Real
  dg_volume_integral_alpha_5 : Real
  dg_volume_integral_alpha_6 : Real
  dg_volume_integral_alpha_7 : Real
  dg_volume_integral_alpha_8 : Real
  dg_volume_integral_beta_x_0 : Real
  dg_volume_integral_beta_x_1 : Real
  dg_volume_integral_beta_x_2 : Real
  dg_volume_integral_beta_x_3 : Real
  dg_volume_integral_beta_x_4 : Real
  dg_volume_integral_beta_x_5 : Real
  dg_volume_integral_beta_x_6 : Real
  dg_volume_integral_beta_x_7 : Real
  dg_volume_integral_beta_x_8 : Real
  dg_volume_integral_beta_y_0 : Real
  dg_volume_integral_beta_y_1 : Real
  dg_volume_integral_beta_y_2 : Real
  dg_volume_integral_beta_y_3 : Real
  dg_volume_integral_beta_y_4 : Real
  dg_volume_integral_beta_y_5 : Real
  dg_volume_integral_beta_y_6 : Real
  dg_volume_integral_beta_y_7 : Real
  dg_volume_integral_beta_y_8 : Real
  dg_volume_integral_beta_z_0 : Real
  dg_volume_integral_beta_z_1 : Real
  dg_volume_integral_beta_z_2 : Real
  dg_volume_integral_beta_z_3 : Real
  dg_volume_integral_beta_z_4 : Real
  dg_volume_integral_beta_z_5 : Real
  dg_volume_integral_beta_z_6 : Real
  dg_volume_integral_beta_z_7 : Real
  dg_volume_integral_beta_z_8 : Real

structure VolumeIntegral2D where
  xVolumeIntegral : VolumeIntegral
  yVolumeIntegral : VolumeIntegral

noncomputable def xVolumeIntegralExprs  (C : Coordinates) (P : Parameters) (U_DG : ModalState) : VolumeIntegral :=
  let x := C.x
  let y := C.y
  let Dx_0 := U_DG.dg_state_Dx_0
  let Dx_1 := U_DG.dg_state_Dx_1
  let Dx_2 := U_DG.dg_state_Dx_2
  let Dx_3 := U_DG.dg_state_Dx_3
  let Dx_4 := U_DG.dg_state_Dx_4
  let Dx_5 := U_DG.dg_state_Dx_5
  let Dx_6 := U_DG.dg_state_Dx_6
  let Dx_7 := U_DG.dg_state_Dx_7
  let Dx_8 := U_DG.dg_state_Dx_8
  let Dy_0 := U_DG.dg_state_Dy_0
  let Dy_1 := U_DG.dg_state_Dy_1
  let Dy_2 := U_DG.dg_state_Dy_2
  let Dy_3 := U_DG.dg_state_Dy_3
  let Dy_4 := U_DG.dg_state_Dy_4
  let Dy_5 := U_DG.dg_state_Dy_5
  let Dy_6 := U_DG.dg_state_Dy_6
  let Dy_7 := U_DG.dg_state_Dy_7
  let Dy_8 := U_DG.dg_state_Dy_8
  let Dz_0 := U_DG.dg_state_Dz_0
  let Dz_1 := U_DG.dg_state_Dz_1
  let Dz_2 := U_DG.dg_state_Dz_2
  let Dz_3 := U_DG.dg_state_Dz_3
  let Dz_4 := U_DG.dg_state_Dz_4
  let Dz_5 := U_DG.dg_state_Dz_5
  let Dz_6 := U_DG.dg_state_Dz_6
  let Dz_7 := U_DG.dg_state_Dz_7
  let Dz_8 := U_DG.dg_state_Dz_8
  let Bx_0 := U_DG.dg_state_Bx_0
  let Bx_1 := U_DG.dg_state_Bx_1
  let Bx_2 := U_DG.dg_state_Bx_2
  let Bx_3 := U_DG.dg_state_Bx_3
  let Bx_4 := U_DG.dg_state_Bx_4
  let Bx_5 := U_DG.dg_state_Bx_5
  let Bx_6 := U_DG.dg_state_Bx_6
  let Bx_7 := U_DG.dg_state_Bx_7
  let Bx_8 := U_DG.dg_state_Bx_8
  let By_0 := U_DG.dg_state_By_0
  let By_1 := U_DG.dg_state_By_1
  let By_2 := U_DG.dg_state_By_2
  let By_3 := U_DG.dg_state_By_3
  let By_4 := U_DG.dg_state_By_4
  let By_5 := U_DG.dg_state_By_5
  let By_6 := U_DG.dg_state_By_6
  let By_7 := U_DG.dg_state_By_7
  let By_8 := U_DG.dg_state_By_8
  let Bz_0 := U_DG.dg_state_Bz_0
  let Bz_1 := U_DG.dg_state_Bz_1
  let Bz_2 := U_DG.dg_state_Bz_2
  let Bz_3 := U_DG.dg_state_Bz_3
  let Bz_4 := U_DG.dg_state_Bz_4
  let Bz_5 := U_DG.dg_state_Bz_5
  let Bz_6 := U_DG.dg_state_Bz_6
  let Bz_7 := U_DG.dg_state_Bz_7
  let Bz_8 := U_DG.dg_state_Bz_8
  let phi_0 := U_DG.dg_state_phi_0
  let phi_1 := U_DG.dg_state_phi_1
  let phi_2 := U_DG.dg_state_phi_2
  let phi_3 := U_DG.dg_state_phi_3
  let phi_4 := U_DG.dg_state_phi_4
  let phi_5 := U_DG.dg_state_phi_5
  let phi_6 := U_DG.dg_state_phi_6
  let phi_7 := U_DG.dg_state_phi_7
  let phi_8 := U_DG.dg_state_phi_8
  let psi_0 := U_DG.dg_state_psi_0
  let psi_1 := U_DG.dg_state_psi_1
  let psi_2 := U_DG.dg_state_psi_2
  let psi_3 := U_DG.dg_state_psi_3
  let psi_4 := U_DG.dg_state_psi_4
  let psi_5 := U_DG.dg_state_psi_5
  let psi_6 := U_DG.dg_state_psi_6
  let psi_7 := U_DG.dg_state_psi_7
  let psi_8 := U_DG.dg_state_psi_8
  let alpha_0 := U_DG.dg_state_alpha_0
  let alpha_1 := U_DG.dg_state_alpha_1
  let alpha_2 := U_DG.dg_state_alpha_2
  let alpha_3 := U_DG.dg_state_alpha_3
  let alpha_4 := U_DG.dg_state_alpha_4
  let alpha_5 := U_DG.dg_state_alpha_5
  let alpha_6 := U_DG.dg_state_alpha_6
  let alpha_7 := U_DG.dg_state_alpha_7
  let alpha_8 := U_DG.dg_state_alpha_8
  let beta_x_0 := U_DG.dg_state_beta_x_0
  let beta_x_1 := U_DG.dg_state_beta_x_1
  let beta_x_2 := U_DG.dg_state_beta_x_2
  let beta_x_3 := U_DG.dg_state_beta_x_3
  let beta_x_4 := U_DG.dg_state_beta_x_4
  let beta_x_5 := U_DG.dg_state_beta_x_5
  let beta_x_6 := U_DG.dg_state_beta_x_6
  let beta_x_7 := U_DG.dg_state_beta_x_7
  let beta_x_8 := U_DG.dg_state_beta_x_8
  let beta_y_0 := U_DG.dg_state_beta_y_0
  let beta_y_1 := U_DG.dg_state_beta_y_1
  let beta_y_2 := U_DG.dg_state_beta_y_2
  let beta_y_3 := U_DG.dg_state_beta_y_3
  let beta_y_4 := U_DG.dg_state_beta_y_4
  let beta_y_5 := U_DG.dg_state_beta_y_5
  let beta_y_6 := U_DG.dg_state_beta_y_6
  let beta_y_7 := U_DG.dg_state_beta_y_7
  let beta_y_8 := U_DG.dg_state_beta_y_8
  let beta_z_0 := U_DG.dg_state_beta_z_0
  let beta_z_1 := U_DG.dg_state_beta_z_1
  let beta_z_2 := U_DG.dg_state_beta_z_2
  let beta_z_3 := U_DG.dg_state_beta_z_3
  let beta_z_4 := U_DG.dg_state_beta_z_4
  let beta_z_5 := U_DG.dg_state_beta_z_5
  let beta_z_6 := U_DG.dg_state_beta_z_6
  let beta_z_7 := U_DG.dg_state_beta_z_7
  let beta_z_8 := U_DG.dg_state_beta_z_8
  let c := P.c
  let chi := P.chi
  let gamma := P.gamma
  let expr1 := (5 / 9)
  let expr2 := (c * c)
  let expr3 := (Real.sqrt (3 / 5))
  let expr4 := (-(expr3))
  let expr5 := (expr4 * phi_1)
  let expr6 := ((2 / 5 : Real) * phi_2)
  let expr7 := (expr4 * phi_3)
  let expr8 := ((2 / 5 : Real) * expr4 * phi_5)
  let expr9 := ((2 / 5 : Real) * phi_6)
  let expr10 := (expr4 * (2 / 5 : Real) * phi_7)
  let expr11 := ((2 / 5 : Real) * (2 / 5 : Real) * phi_8)
  let expr12 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr7 + (expr4 * expr4 * phi_4) + expr8 + expr9 + expr10 +
    expr11)))
  let expr13 := (8 / 9)
  let expr14 := ((-1 / 2 : Real) * phi_2)
  let expr15 := ((-1 / 2 : Real) * (2 / 5 : Real) * phi_8)
  let expr16 := (expr2 * (chi * (phi_0 + expr14 + expr7 + ((-1 / 2 : Real) * expr4 * phi_5) + expr9 + expr15)))
  let expr17 := (expr3 * phi_1)
  let expr18 := (expr3 * (2 / 5 : Real) * phi_7)
  let expr19 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr7 + (expr3 * expr4 * phi_4) + expr8 + expr9 + expr18 +
    expr11)))
  let expr20 := ((-1 / 2 : Real) * phi_6)
  let expr21 := ((2 / 5 : Real) * (-1 / 2 : Real) * phi_8)
  let expr22 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr20 + (expr4 * (-1 / 2 : Real) * phi_7) + expr21)))
  let expr23 := (expr2 * (chi * (phi_0 + expr14 + expr20 + ((-1 / 2 : Real) * (-1 / 2 : Real) * phi_8))))
  let expr24 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr20 + (expr3 * (-1 / 2 : Real) * phi_7) + expr21)))
  let expr25 := (expr3 * phi_3)
  let expr26 := ((2 / 5 : Real) * expr3 * phi_5)
  let expr27 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr25 + (expr4 * expr3 * phi_4) + expr26 + expr9 + expr10 +
    expr11)))
  let expr28 := (expr2 * (chi * (phi_0 + expr14 + expr25 + ((-1 / 2 : Real) * expr3 * phi_5) + expr9 + expr15)))
  let expr29 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr25 + (expr3 * expr3 * phi_4) + expr26 + expr9 + expr18 +
    expr11)))
  let expr30 := ((expr1 * expr1 * expr12) + (expr13 * expr1 * expr16) + (expr1 * expr1 * expr19) + (expr1 * expr13 *
    expr22) + (expr13 * expr13 * expr23) + (expr1 * expr13 * expr24) + (expr1 * expr1 * expr27) + (expr13 * expr1 *
    expr28) + (expr1 * expr1 * expr29))
  let expr31 := (expr4 * alpha_1)
  let expr32 := ((2 / 5 : Real) * alpha_2)
  let expr33 := (expr4 * alpha_3)
  let expr34 := ((2 / 5 : Real) * expr4 * alpha_5)
  let expr35 := ((2 / 5 : Real) * alpha_6)
  let expr36 := (expr4 * (2 / 5 : Real) * alpha_7)
  let expr37 := ((2 / 5 : Real) * (2 / 5 : Real) * alpha_8)
  let expr38 := (alpha_0 + expr31 + expr32 + expr33 + (expr4 * expr4 * alpha_4) + expr34 + expr35 + expr36 + expr37)
  let expr39 := (expr4 * Bz_1)
  let expr40 := ((2 / 5 : Real) * Bz_2)
  let expr41 := (expr4 * Bz_3)
  let expr42 := ((2 / 5 : Real) * expr4 * Bz_5)
  let expr43 := ((2 / 5 : Real) * Bz_6)
  let expr44 := (expr4 * (2 / 5 : Real) * Bz_7)
  let expr45 := ((2 / 5 : Real) * (2 / 5 : Real) * Bz_8)
  let expr46 := (Bz_0 + expr39 + expr40 + expr41 + (expr4 * expr4 * Bz_4) + expr42 + expr43 + expr44 + expr45)
  let expr47 := (expr4 * beta_x_1)
  let expr48 := ((2 / 5 : Real) * beta_x_2)
  let expr49 := (expr4 * beta_x_3)
  let expr50 := ((2 / 5 : Real) * expr4 * beta_x_5)
  let expr51 := ((2 / 5 : Real) * beta_x_6)
  let expr52 := (expr4 * (2 / 5 : Real) * beta_x_7)
  let expr53 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_x_8)
  let expr54 := (beta_x_0 + expr47 + expr48 + expr49 + (expr4 * expr4 * beta_x_4) + expr50 + expr51 + expr52 + expr53)
  let expr55 := (expr4 * Dy_1)
  let expr56 := ((2 / 5 : Real) * Dy_2)
  let expr57 := (expr4 * Dy_3)
  let expr58 := ((2 / 5 : Real) * expr4 * Dy_5)
  let expr59 := ((2 / 5 : Real) * Dy_6)
  let expr60 := (expr4 * (2 / 5 : Real) * Dy_7)
  let expr61 := ((2 / 5 : Real) * (2 / 5 : Real) * Dy_8)
  let expr62 := (Dy_0 + expr55 + expr56 + expr57 + (expr4 * expr4 * Dy_4) + expr58 + expr59 + expr60 + expr61)
  let expr63 := (expr4 * beta_y_1)
  let expr64 := ((2 / 5 : Real) * beta_y_2)
  let expr65 := (expr4 * beta_y_3)
  let expr66 := ((2 / 5 : Real) * expr4 * beta_y_5)
  let expr67 := ((2 / 5 : Real) * beta_y_6)
  let expr68 := (expr4 * (2 / 5 : Real) * beta_y_7)
  let expr69 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_y_8)
  let expr70 := (beta_y_0 + expr63 + expr64 + expr65 + (expr4 * expr4 * beta_y_4) + expr66 + expr67 + expr68 + expr69)
  let expr71 := (expr4 * Dx_1)
  let expr72 := ((2 / 5 : Real) * Dx_2)
  let expr73 := (expr4 * Dx_3)
  let expr74 := ((2 / 5 : Real) * expr4 * Dx_5)
  let expr75 := ((2 / 5 : Real) * Dx_6)
  let expr76 := (expr4 * (2 / 5 : Real) * Dx_7)
  let expr77 := ((2 / 5 : Real) * (2 / 5 : Real) * Dx_8)
  let expr78 := (Dx_0 + expr71 + expr72 + expr73 + (expr4 * expr4 * Dx_4) + expr74 + expr75 + expr76 + expr77)
  let expr79 := (expr2 * ((expr38 * expr46) - ((expr54 * expr62) - (expr70 * expr78))))
  let expr80 := ((-1 / 2 : Real) * alpha_2)
  let expr81 := ((-1 / 2 : Real) * (2 / 5 : Real) * alpha_8)
  let expr82 := (alpha_0 + expr80 + expr33 + ((-1 / 2 : Real) * expr4 * alpha_5) + expr35 + expr81)
  let expr83 := ((-1 / 2 : Real) * Bz_2)
  let expr84 := ((-1 / 2 : Real) * (2 / 5 : Real) * Bz_8)
  let expr85 := (Bz_0 + expr83 + expr41 + ((-1 / 2 : Real) * expr4 * Bz_5) + expr43 + expr84)
  let expr86 := ((-1 / 2 : Real) * beta_x_2)
  let expr87 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_x_8)
  let expr88 := (beta_x_0 + expr86 + expr49 + ((-1 / 2 : Real) * expr4 * beta_x_5) + expr51 + expr87)
  let expr89 := ((-1 / 2 : Real) * Dy_2)
  let expr90 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dy_8)
  let expr91 := (Dy_0 + expr89 + expr57 + ((-1 / 2 : Real) * expr4 * Dy_5) + expr59 + expr90)
  let expr92 := ((-1 / 2 : Real) * beta_y_2)
  let expr93 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_y_8)
  let expr94 := (beta_y_0 + expr92 + expr65 + ((-1 / 2 : Real) * expr4 * beta_y_5) + expr67 + expr93)
  let expr95 := ((-1 / 2 : Real) * Dx_2)
  let expr96 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dx_8)
  let expr97 := (Dx_0 + expr95 + expr73 + ((-1 / 2 : Real) * expr4 * Dx_5) + expr75 + expr96)
  let expr98 := (expr2 * ((expr82 * expr85) - ((expr88 * expr91) - (expr94 * expr97))))
  let expr99 := (expr3 * alpha_1)
  let expr100 := (expr3 * (2 / 5 : Real) * alpha_7)
  let expr101 := (alpha_0 + expr99 + expr32 + expr33 + (expr3 * expr4 * alpha_4) + expr34 + expr35 + expr100 + expr37)
  let expr102 := (expr3 * Bz_1)
  let expr103 := (expr3 * (2 / 5 : Real) * Bz_7)
  let expr104 := (Bz_0 + expr102 + expr40 + expr41 + (expr3 * expr4 * Bz_4) + expr42 + expr43 + expr103 + expr45)
  let expr105 := (expr3 * beta_x_1)
  let expr106 := (expr3 * (2 / 5 : Real) * beta_x_7)
  let expr107 := (beta_x_0 + expr105 + expr48 + expr49 + (expr3 * expr4 * beta_x_4) + expr50 + expr51 + expr106 +
    expr53)
  let expr108 := (expr3 * Dy_1)
  let expr109 := (expr3 * (2 / 5 : Real) * Dy_7)
  let expr110 := (Dy_0 + expr108 + expr56 + expr57 + (expr3 * expr4 * Dy_4) + expr58 + expr59 + expr109 + expr61)
  let expr111 := (expr3 * beta_y_1)
  let expr112 := (expr3 * (2 / 5 : Real) * beta_y_7)
  let expr113 := (beta_y_0 + expr111 + expr64 + expr65 + (expr3 * expr4 * beta_y_4) + expr66 + expr67 + expr112 +
    expr69)
  let expr114 := (expr3 * Dx_1)
  let expr115 := (expr3 * (2 / 5 : Real) * Dx_7)
  let expr116 := (Dx_0 + expr114 + expr72 + expr73 + (expr3 * expr4 * Dx_4) + expr74 + expr75 + expr115 + expr77)
  let expr117 := (expr2 * ((expr101 * expr104) - ((expr107 * expr110) - (expr113 * expr116))))
  let expr118 := ((-1 / 2 : Real) * alpha_6)
  let expr119 := ((2 / 5 : Real) * (-1 / 2 : Real) * alpha_8)
  let expr120 := (alpha_0 + expr31 + expr32 + expr118 + (expr4 * (-1 / 2 : Real) * alpha_7) + expr119)
  let expr121 := ((-1 / 2 : Real) * Bz_6)
  let expr122 := ((2 / 5 : Real) * (-1 / 2 : Real) * Bz_8)
  let expr123 := (Bz_0 + expr39 + expr40 + expr121 + (expr4 * (-1 / 2 : Real) * Bz_7) + expr122)
  let expr124 := ((-1 / 2 : Real) * beta_x_6)
  let expr125 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_x_8)
  let expr126 := (beta_x_0 + expr47 + expr48 + expr124 + (expr4 * (-1 / 2 : Real) * beta_x_7) + expr125)
  let expr127 := ((-1 / 2 : Real) * Dy_6)
  let expr128 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dy_8)
  let expr129 := (Dy_0 + expr55 + expr56 + expr127 + (expr4 * (-1 / 2 : Real) * Dy_7) + expr128)
  let expr130 := ((-1 / 2 : Real) * beta_y_6)
  let expr131 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_y_8)
  let expr132 := (beta_y_0 + expr63 + expr64 + expr130 + (expr4 * (-1 / 2 : Real) * beta_y_7) + expr131)
  let expr133 := ((-1 / 2 : Real) * Dx_6)
  let expr134 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dx_8)
  let expr135 := (Dx_0 + expr71 + expr72 + expr133 + (expr4 * (-1 / 2 : Real) * Dx_7) + expr134)
  let expr136 := (expr2 * ((expr120 * expr123) - ((expr126 * expr129) - (expr132 * expr135))))
  let expr137 := (alpha_0 + expr80 + expr118 + ((-1 / 2 : Real) * (-1 / 2 : Real) * alpha_8))
  let expr138 := (Bz_0 + expr83 + expr121 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Bz_8))
  let expr139 := (beta_x_0 + expr86 + expr124 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_x_8))
  let expr140 := (Dy_0 + expr89 + expr127 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dy_8))
  let expr141 := (beta_y_0 + expr92 + expr130 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_y_8))
  let expr142 := (Dx_0 + expr95 + expr133 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dx_8))
  let expr143 := (expr2 * ((expr137 * expr138) - ((expr139 * expr140) - (expr141 * expr142))))
  let expr144 := (alpha_0 + expr99 + expr32 + expr118 + (expr3 * (-1 / 2 : Real) * alpha_7) + expr119)
  let expr145 := (Bz_0 + expr102 + expr40 + expr121 + (expr3 * (-1 / 2 : Real) * Bz_7) + expr122)
  let expr146 := (beta_x_0 + expr105 + expr48 + expr124 + (expr3 * (-1 / 2 : Real) * beta_x_7) + expr125)
  let expr147 := (Dy_0 + expr108 + expr56 + expr127 + (expr3 * (-1 / 2 : Real) * Dy_7) + expr128)
  let expr148 := (beta_y_0 + expr111 + expr64 + expr130 + (expr3 * (-1 / 2 : Real) * beta_y_7) + expr131)
  let expr149 := (Dx_0 + expr114 + expr72 + expr133 + (expr3 * (-1 / 2 : Real) * Dx_7) + expr134)
  let expr150 := (expr2 * ((expr144 * expr145) - ((expr146 * expr147) - (expr148 * expr149))))
  let expr151 := (expr3 * alpha_3)
  let expr152 := ((2 / 5 : Real) * expr3 * alpha_5)
  let expr153 := (alpha_0 + expr31 + expr32 + expr151 + (expr4 * expr3 * alpha_4) + expr152 + expr35 + expr36 + expr37)
  let expr154 := (expr3 * Bz_3)
  let expr155 := ((2 / 5 : Real) * expr3 * Bz_5)
  let expr156 := (Bz_0 + expr39 + expr40 + expr154 + (expr4 * expr3 * Bz_4) + expr155 + expr43 + expr44 + expr45)
  let expr157 := (expr3 * beta_x_3)
  let expr158 := ((2 / 5 : Real) * expr3 * beta_x_5)
  let expr159 := (beta_x_0 + expr47 + expr48 + expr157 + (expr4 * expr3 * beta_x_4) + expr158 + expr51 + expr52 +
    expr53)
  let expr160 := (expr3 * Dy_3)
  let expr161 := ((2 / 5 : Real) * expr3 * Dy_5)
  let expr162 := (Dy_0 + expr55 + expr56 + expr160 + (expr4 * expr3 * Dy_4) + expr161 + expr59 + expr60 + expr61)
  let expr163 := (expr3 * beta_y_3)
  let expr164 := ((2 / 5 : Real) * expr3 * beta_y_5)
  let expr165 := (beta_y_0 + expr63 + expr64 + expr163 + (expr4 * expr3 * beta_y_4) + expr164 + expr67 + expr68 +
    expr69)
  let expr166 := (expr3 * Dx_3)
  let expr167 := ((2 / 5 : Real) * expr3 * Dx_5)
  let expr168 := (Dx_0 + expr71 + expr72 + expr166 + (expr4 * expr3 * Dx_4) + expr167 + expr75 + expr76 + expr77)
  let expr169 := (expr2 * ((expr153 * expr156) - ((expr159 * expr162) - (expr165 * expr168))))
  let expr170 := (alpha_0 + expr80 + expr151 + ((-1 / 2 : Real) * expr3 * alpha_5) + expr35 + expr81)
  let expr171 := (Bz_0 + expr83 + expr154 + ((-1 / 2 : Real) * expr3 * Bz_5) + expr43 + expr84)
  let expr172 := (beta_x_0 + expr86 + expr157 + ((-1 / 2 : Real) * expr3 * beta_x_5) + expr51 + expr87)
  let expr173 := (Dy_0 + expr89 + expr160 + ((-1 / 2 : Real) * expr3 * Dy_5) + expr59 + expr90)
  let expr174 := (beta_y_0 + expr92 + expr163 + ((-1 / 2 : Real) * expr3 * beta_y_5) + expr67 + expr93)
  let expr175 := (Dx_0 + expr95 + expr166 + ((-1 / 2 : Real) * expr3 * Dx_5) + expr75 + expr96)
  let expr176 := (expr2 * ((expr170 * expr171) - ((expr172 * expr173) - (expr174 * expr175))))
  let expr177 := (alpha_0 + expr99 + expr32 + expr151 + (expr3 * expr3 * alpha_4) + expr152 + expr35 + expr100 + expr37)
  let expr178 := (Bz_0 + expr102 + expr40 + expr154 + (expr3 * expr3 * Bz_4) + expr155 + expr43 + expr103 + expr45)
  let expr179 := (beta_x_0 + expr105 + expr48 + expr157 + (expr3 * expr3 * beta_x_4) + expr158 + expr51 + expr106 +
    expr53)
  let expr180 := (Dy_0 + expr108 + expr56 + expr160 + (expr3 * expr3 * Dy_4) + expr161 + expr59 + expr109 + expr61)
  let expr181 := (beta_y_0 + expr111 + expr64 + expr163 + (expr3 * expr3 * beta_y_4) + expr164 + expr67 + expr112 +
    expr69)
  let expr182 := (Dx_0 + expr114 + expr72 + expr166 + (expr3 * expr3 * Dx_4) + expr167 + expr75 + expr115 + expr77)
  let expr183 := (expr2 * ((expr177 * expr178) - ((expr179 * expr180) - (expr181 * expr182))))
  let expr184 := (expr4 * By_1)
  let expr185 := ((2 / 5 : Real) * By_2)
  let expr186 := (expr4 * By_3)
  let expr187 := ((2 / 5 : Real) * expr4 * By_5)
  let expr188 := ((2 / 5 : Real) * By_6)
  let expr189 := (expr4 * (2 / 5 : Real) * By_7)
  let expr190 := ((2 / 5 : Real) * (2 / 5 : Real) * By_8)
  let expr191 := (By_0 + expr184 + expr185 + expr186 + (expr4 * expr4 * By_4) + expr187 + expr188 + expr189 + expr190)
  let expr192 := (expr4 * Dz_1)
  let expr193 := ((2 / 5 : Real) * Dz_2)
  let expr194 := (expr4 * Dz_3)
  let expr195 := ((2 / 5 : Real) * expr4 * Dz_5)
  let expr196 := ((2 / 5 : Real) * Dz_6)
  let expr197 := (expr4 * (2 / 5 : Real) * Dz_7)
  let expr198 := ((2 / 5 : Real) * (2 / 5 : Real) * Dz_8)
  let expr199 := (Dz_0 + expr192 + expr193 + expr194 + (expr4 * expr4 * Dz_4) + expr195 + expr196 + expr197 + expr198)
  let expr200 := (expr4 * beta_z_1)
  let expr201 := ((2 / 5 : Real) * beta_z_2)
  let expr202 := (expr4 * beta_z_3)
  let expr203 := ((2 / 5 : Real) * expr4 * beta_z_5)
  let expr204 := ((2 / 5 : Real) * beta_z_6)
  let expr205 := (expr4 * (2 / 5 : Real) * beta_z_7)
  let expr206 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_z_8)
  let expr207 := (beta_z_0 + expr200 + expr201 + expr202 + (expr4 * expr4 * beta_z_4) + expr203 + expr204 + expr205 +
    expr206)
  let expr208 := ((expr38 * expr191) + (-(((expr54 * expr199) - (expr207 * expr78)))))
  let expr209 := (-((expr2 * expr208)))
  let expr210 := ((-1 / 2 : Real) * By_2)
  let expr211 := ((-1 / 2 : Real) * (2 / 5 : Real) * By_8)
  let expr212 := (By_0 + expr210 + expr186 + ((-1 / 2 : Real) * expr4 * By_5) + expr188 + expr211)
  let expr213 := ((-1 / 2 : Real) * Dz_2)
  let expr214 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dz_8)
  let expr215 := (Dz_0 + expr213 + expr194 + ((-1 / 2 : Real) * expr4 * Dz_5) + expr196 + expr214)
  let expr216 := ((-1 / 2 : Real) * beta_z_2)
  let expr217 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_z_8)
  let expr218 := (beta_z_0 + expr216 + expr202 + ((-1 / 2 : Real) * expr4 * beta_z_5) + expr204 + expr217)
  let expr219 := ((expr82 * expr212) + (-(((expr88 * expr215) - (expr218 * expr97)))))
  let expr220 := (-((expr2 * expr219)))
  let expr221 := (expr3 * By_1)
  let expr222 := (expr3 * (2 / 5 : Real) * By_7)
  let expr223 := (By_0 + expr221 + expr185 + expr186 + (expr3 * expr4 * By_4) + expr187 + expr188 + expr222 + expr190)
  let expr224 := (expr3 * Dz_1)
  let expr225 := (expr3 * (2 / 5 : Real) * Dz_7)
  let expr226 := (Dz_0 + expr224 + expr193 + expr194 + (expr3 * expr4 * Dz_4) + expr195 + expr196 + expr225 + expr198)
  let expr227 := (expr3 * beta_z_1)
  let expr228 := (expr3 * (2 / 5 : Real) * beta_z_7)
  let expr229 := (beta_z_0 + expr227 + expr201 + expr202 + (expr3 * expr4 * beta_z_4) + expr203 + expr204 + expr228 +
    expr206)
  let expr230 := ((expr101 * expr223) + (-(((expr107 * expr226) - (expr229 * expr116)))))
  let expr231 := (-((expr2 * expr230)))
  let expr232 := ((-1 / 2 : Real) * By_6)
  let expr233 := ((2 / 5 : Real) * (-1 / 2 : Real) * By_8)
  let expr234 := (By_0 + expr184 + expr185 + expr232 + (expr4 * (-1 / 2 : Real) * By_7) + expr233)
  let expr235 := ((-1 / 2 : Real) * Dz_6)
  let expr236 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dz_8)
  let expr237 := (Dz_0 + expr192 + expr193 + expr235 + (expr4 * (-1 / 2 : Real) * Dz_7) + expr236)
  let expr238 := ((-1 / 2 : Real) * beta_z_6)
  let expr239 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_z_8)
  let expr240 := (beta_z_0 + expr200 + expr201 + expr238 + (expr4 * (-1 / 2 : Real) * beta_z_7) + expr239)
  let expr241 := ((expr120 * expr234) + (-(((expr126 * expr237) - (expr240 * expr135)))))
  let expr242 := (-((expr2 * expr241)))
  let expr243 := (By_0 + expr210 + expr232 + ((-1 / 2 : Real) * (-1 / 2 : Real) * By_8))
  let expr244 := (Dz_0 + expr213 + expr235 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dz_8))
  let expr245 := (beta_z_0 + expr216 + expr238 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_z_8))
  let expr246 := ((expr137 * expr243) + (-(((expr139 * expr244) - (expr245 * expr142)))))
  let expr247 := (-((expr2 * expr246)))
  let expr248 := (By_0 + expr221 + expr185 + expr232 + (expr3 * (-1 / 2 : Real) * By_7) + expr233)
  let expr249 := (Dz_0 + expr224 + expr193 + expr235 + (expr3 * (-1 / 2 : Real) * Dz_7) + expr236)
  let expr250 := (beta_z_0 + expr227 + expr201 + expr238 + (expr3 * (-1 / 2 : Real) * beta_z_7) + expr239)
  let expr251 := ((expr144 * expr248) + (-(((expr146 * expr249) - (expr250 * expr149)))))
  let expr252 := (-((expr2 * expr251)))
  let expr253 := (expr3 * By_3)
  let expr254 := ((2 / 5 : Real) * expr3 * By_5)
  let expr255 := (By_0 + expr184 + expr185 + expr253 + (expr4 * expr3 * By_4) + expr254 + expr188 + expr189 + expr190)
  let expr256 := (expr3 * Dz_3)
  let expr257 := ((2 / 5 : Real) * expr3 * Dz_5)
  let expr258 := (Dz_0 + expr192 + expr193 + expr256 + (expr4 * expr3 * Dz_4) + expr257 + expr196 + expr197 + expr198)
  let expr259 := (expr3 * beta_z_3)
  let expr260 := ((2 / 5 : Real) * expr3 * beta_z_5)
  let expr261 := (beta_z_0 + expr200 + expr201 + expr259 + (expr4 * expr3 * beta_z_4) + expr260 + expr204 + expr205 +
    expr206)
  let expr262 := ((expr153 * expr255) + (-(((expr159 * expr258) - (expr261 * expr168)))))
  let expr263 := (-((expr2 * expr262)))
  let expr264 := (By_0 + expr210 + expr253 + ((-1 / 2 : Real) * expr3 * By_5) + expr188 + expr211)
  let expr265 := (Dz_0 + expr213 + expr256 + ((-1 / 2 : Real) * expr3 * Dz_5) + expr196 + expr214)
  let expr266 := (beta_z_0 + expr216 + expr259 + ((-1 / 2 : Real) * expr3 * beta_z_5) + expr204 + expr217)
  let expr267 := ((expr170 * expr264) + (-(((expr172 * expr265) - (expr266 * expr175)))))
  let expr268 := (-((expr2 * expr267)))
  let expr269 := (By_0 + expr221 + expr185 + expr253 + (expr3 * expr3 * By_4) + expr254 + expr188 + expr222 + expr190)
  let expr270 := (Dz_0 + expr224 + expr193 + expr256 + (expr3 * expr3 * Dz_4) + expr257 + expr196 + expr225 + expr198)
  let expr271 := (beta_z_0 + expr227 + expr201 + expr259 + (expr3 * expr3 * beta_z_4) + expr260 + expr204 + expr228 +
    expr206)
  let expr272 := ((expr177 * expr269) + (-(((expr179 * expr270) - (expr271 * expr182)))))
  let expr273 := (-((expr2 * expr272)))
  let expr274 := (expr4 * psi_1)
  let expr275 := ((2 / 5 : Real) * psi_2)
  let expr276 := (expr4 * psi_3)
  let expr277 := ((2 / 5 : Real) * expr4 * psi_5)
  let expr278 := ((2 / 5 : Real) * psi_6)
  let expr279 := (expr4 * (2 / 5 : Real) * psi_7)
  let expr280 := ((2 / 5 : Real) * (2 / 5 : Real) * psi_8)
  let expr281 := (gamma * (psi_0 + expr274 + expr275 + expr276 + (expr4 * expr4 * psi_4) + expr277 + expr278 + expr279 +
    expr280))
  let expr282 := ((-1 / 2 : Real) * psi_2)
  let expr283 := ((-1 / 2 : Real) * (2 / 5 : Real) * psi_8)
  let expr284 := (gamma * (psi_0 + expr282 + expr276 + ((-1 / 2 : Real) * expr4 * psi_5) + expr278 + expr283))
  let expr285 := (expr3 * psi_1)
  let expr286 := (expr3 * (2 / 5 : Real) * psi_7)
  let expr287 := (gamma * (psi_0 + expr285 + expr275 + expr276 + (expr3 * expr4 * psi_4) + expr277 + expr278 + expr286 +
    expr280))
  let expr288 := ((-1 / 2 : Real) * psi_6)
  let expr289 := ((2 / 5 : Real) * (-1 / 2 : Real) * psi_8)
  let expr290 := (gamma * (psi_0 + expr274 + expr275 + expr288 + (expr4 * (-1 / 2 : Real) * psi_7) + expr289))
  let expr291 := (gamma * (psi_0 + expr282 + expr288 + ((-1 / 2 : Real) * (-1 / 2 : Real) * psi_8)))
  let expr292 := (gamma * (psi_0 + expr285 + expr275 + expr288 + (expr3 * (-1 / 2 : Real) * psi_7) + expr289))
  let expr293 := (expr3 * psi_3)
  let expr294 := ((2 / 5 : Real) * expr3 * psi_5)
  let expr295 := (gamma * (psi_0 + expr274 + expr275 + expr293 + (expr4 * expr3 * psi_4) + expr294 + expr278 + expr279 +
    expr280))
  let expr296 := (gamma * (psi_0 + expr282 + expr293 + ((-1 / 2 : Real) * expr3 * psi_5) + expr278 + expr283))
  let expr297 := (gamma * (psi_0 + expr285 + expr275 + expr293 + (expr3 * expr3 * psi_4) + expr294 + expr278 + expr286 +
    expr280))
  let expr298 := ((expr1 * expr1 * expr281) + (expr13 * expr1 * expr284) + (expr1 * expr1 * expr287) + (expr1 * expr13 *
    expr290) + (expr13 * expr13 * expr291) + (expr1 * expr13 * expr292) + (expr1 * expr1 * expr295) + (expr13 * expr1 *
    expr296) + (expr1 * expr1 * expr297))
  let expr299 := (expr4 * Bx_1)
  let expr300 := ((2 / 5 : Real) * Bx_2)
  let expr301 := (expr4 * Bx_3)
  let expr302 := ((2 / 5 : Real) * expr4 * Bx_5)
  let expr303 := ((2 / 5 : Real) * Bx_6)
  let expr304 := (expr4 * (2 / 5 : Real) * Bx_7)
  let expr305 := ((2 / 5 : Real) * (2 / 5 : Real) * Bx_8)
  let expr306 := (Bx_0 + expr299 + expr300 + expr301 + (expr4 * expr4 * Bx_4) + expr302 + expr303 + expr304 + expr305)
  let expr307 := ((expr38 * expr199) + (-(((expr54 * expr191) - (expr70 * expr306)))))
  let expr308 := (-(expr307))
  let expr309 := ((-1 / 2 : Real) * Bx_2)
  let expr310 := ((-1 / 2 : Real) * (2 / 5 : Real) * Bx_8)
  let expr311 := (Bx_0 + expr309 + expr301 + ((-1 / 2 : Real) * expr4 * Bx_5) + expr303 + expr310)
  let expr312 := ((expr82 * expr215) + (-(((expr88 * expr212) - (expr94 * expr311)))))
  let expr313 := (-(expr312))
  let expr314 := (expr3 * Bx_1)
  let expr315 := (expr3 * (2 / 5 : Real) * Bx_7)
  let expr316 := (Bx_0 + expr314 + expr300 + expr301 + (expr3 * expr4 * Bx_4) + expr302 + expr303 + expr315 + expr305)
  let expr317 := ((expr101 * expr226) + (-(((expr107 * expr223) - (expr113 * expr316)))))
  let expr318 := (-(expr317))
  let expr319 := ((-1 / 2 : Real) * Bx_6)
  let expr320 := ((2 / 5 : Real) * (-1 / 2 : Real) * Bx_8)
  let expr321 := (Bx_0 + expr299 + expr300 + expr319 + (expr4 * (-1 / 2 : Real) * Bx_7) + expr320)
  let expr322 := ((expr120 * expr237) + (-(((expr126 * expr234) - (expr132 * expr321)))))
  let expr323 := (-(expr322))
  let expr324 := (Bx_0 + expr309 + expr319 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Bx_8))
  let expr325 := ((expr137 * expr244) + (-(((expr139 * expr243) - (expr141 * expr324)))))
  let expr326 := (-(expr325))
  let expr327 := (Bx_0 + expr314 + expr300 + expr319 + (expr3 * (-1 / 2 : Real) * Bx_7) + expr320)
  let expr328 := ((expr144 * expr249) + (-(((expr146 * expr248) - (expr148 * expr327)))))
  let expr329 := (-(expr328))
  let expr330 := (expr3 * Bx_3)
  let expr331 := ((2 / 5 : Real) * expr3 * Bx_5)
  let expr332 := (Bx_0 + expr299 + expr300 + expr330 + (expr4 * expr3 * Bx_4) + expr331 + expr303 + expr304 + expr305)
  let expr333 := ((expr153 * expr258) + (-(((expr159 * expr255) - (expr165 * expr332)))))
  let expr334 := (-(expr333))
  let expr335 := (Bx_0 + expr309 + expr330 + ((-1 / 2 : Real) * expr3 * Bx_5) + expr303 + expr310)
  let expr336 := ((expr170 * expr265) + (-(((expr172 * expr264) - (expr174 * expr335)))))
  let expr337 := (-(expr336))
  let expr338 := (Bx_0 + expr314 + expr300 + expr330 + (expr3 * expr3 * Bx_4) + expr331 + expr303 + expr315 + expr305)
  let expr339 := ((expr177 * expr270) + (-(((expr179 * expr269) - (expr181 * expr338)))))
  let expr340 := (-(expr339))
  let expr341 := ((expr38 * expr62) - ((expr54 * expr46) - (expr207 * expr306)))
  let expr342 := ((expr82 * expr91) - ((expr88 * expr85) - (expr218 * expr311)))
  let expr343 := ((expr101 * expr110) - ((expr107 * expr104) - (expr229 * expr316)))
  let expr344 := ((expr120 * expr129) - ((expr126 * expr123) - (expr240 * expr321)))
  let expr345 := ((expr137 * expr140) - ((expr139 * expr138) - (expr245 * expr324)))
  let expr346 := ((expr144 * expr147) - ((expr146 * expr145) - (expr250 * expr327)))
  let expr347 := ((expr153 * expr162) - ((expr159 * expr156) - (expr261 * expr332)))
  let expr348 := ((expr170 * expr173) - ((expr172 * expr171) - (expr266 * expr335)))
  let expr349 := ((expr177 * expr180) - ((expr179 * expr178) - (expr271 * expr338)))
  let expr350 := ((expr38 * expr78) + (-(((expr70 * expr46) - (expr207 * expr191)))))
  let expr351 := (chi * expr350)
  let expr352 := ((expr82 * expr97) + (-(((expr94 * expr85) - (expr218 * expr212)))))
  let expr353 := (chi * expr352)
  let expr354 := ((expr101 * expr116) + (-(((expr113 * expr104) - (expr229 * expr223)))))
  let expr355 := (chi * expr354)
  let expr356 := ((expr120 * expr135) + (-(((expr132 * expr123) - (expr240 * expr234)))))
  let expr357 := (chi * expr356)
  let expr358 := ((expr137 * expr142) + (-(((expr141 * expr138) - (expr245 * expr243)))))
  let expr359 := (chi * expr358)
  let expr360 := ((expr144 * expr149) + (-(((expr148 * expr145) - (expr250 * expr248)))))
  let expr361 := (chi * expr360)
  let expr362 := ((expr153 * expr168) + (-(((expr165 * expr156) - (expr261 * expr255)))))
  let expr363 := (chi * expr362)
  let expr364 := ((expr170 * expr175) + (-(((expr174 * expr171) - (expr266 * expr264)))))
  let expr365 := (chi * expr364)
  let expr366 := ((expr177 * expr182) + (-(((expr181 * expr178) - (expr271 * expr269)))))
  let expr367 := (chi * expr366)
  let expr368 := ((expr38 * expr306) - ((expr70 * expr199) - (expr207 * expr62)))
  let expr369 := (expr2 * (gamma * expr368))
  let expr370 := ((expr82 * expr311) - ((expr94 * expr215) - (expr218 * expr91)))
  let expr371 := (expr2 * (gamma * expr370))
  let expr372 := ((expr101 * expr316) - ((expr113 * expr226) - (expr229 * expr110)))
  let expr373 := (expr2 * (gamma * expr372))
  let expr374 := ((expr120 * expr321) - ((expr132 * expr237) - (expr240 * expr129)))
  let expr375 := (expr2 * (gamma * expr374))
  let expr376 := ((expr137 * expr324) - ((expr141 * expr244) - (expr245 * expr140)))
  let expr377 := (expr2 * (gamma * expr376))
  let expr378 := ((expr144 * expr327) - ((expr148 * expr249) - (expr250 * expr147)))
  let expr379 := (expr2 * (gamma * expr378))
  let expr380 := ((expr153 * expr332) - ((expr165 * expr258) - (expr261 * expr162)))
  let expr381 := (expr2 * (gamma * expr380))
  let expr382 := ((expr170 * expr335) - ((expr174 * expr265) - (expr266 * expr173)))
  let expr383 := (expr2 * (gamma * expr382))
  let expr384 := ((expr177 * expr338) - ((expr181 * expr270) - (expr271 * expr180)))
  let expr385 := (expr2 * (gamma * expr384))
  let expr386 := (3 * expr3)
  let expr387 := (-(expr386))
  let expr388 := (expr1 * expr1 * expr387 * expr12)
  let expr389 := (expr1 * expr1 * expr386 * expr29)
  let expr390 := (expr1 * expr1 * expr387 * expr281)
  let expr391 := (expr1 * expr1 * expr386 * expr297)
  let expr392 := (expr1 * expr1 * expr4 * expr12)
  let expr393 := (expr1 * expr1 * expr3 * expr29)
  let expr394 := (expr1 * expr1 * expr4 * expr281)
  let expr395 := (expr1 * expr1 * expr3 * expr297)
  let expr396 := (expr1 * expr1 * (2 / 5 : Real) * expr12)
  let expr397 := (expr1 * expr1 * (2 / 5 : Real) * expr19)
  let expr398 := (expr13 * expr13 * (-1 / 2 : Real) * expr23)
  let expr399 := (expr1 * expr1 * (2 / 5 : Real) * expr27)
  let expr400 := (expr1 * expr1 * (2 / 5 : Real) * expr29)
  let expr401 := (expr1 * expr1 * (2 / 5 : Real) * expr281)
  let expr402 := (expr1 * expr1 * (2 / 5 : Real) * expr287)
  let expr403 := (expr13 * expr13 * (-1 / 2 : Real) * expr291)
  let expr404 := (expr1 * expr1 * (2 / 5 : Real) * expr295)
  let expr405 := (expr1 * expr1 * (2 / 5 : Real) * expr297)
  let expr406 := (-(expr79))
  let expr407 := (-(expr98))
  let expr408 := (-(expr117))
  let expr409 := (-(expr136))
  let expr410 := (-(expr143))
  let expr411 := (-(expr150))
  let expr412 := (-(expr169))
  let expr413 := (-(expr176))
  let expr414 := (-(expr183))
  let expr415 := (expr2 * expr368)
  let expr416 := (expr2 * expr370)
  let expr417 := (expr2 * expr372)
  let expr418 := (expr2 * expr374)
  let expr419 := (expr2 * expr376)
  let expr420 := (expr2 * expr378)
  let expr421 := (expr2 * expr380)
  let expr422 := (expr2 * expr382)
  let expr423 := (expr2 * expr384)
  let expr424 := (-(expr350))
  let expr425 := (-(expr352))
  let expr426 := (-(expr354))
  let expr427 := (-(expr356))
  let expr428 := (-(expr358))
  let expr429 := (-(expr360))
  let expr430 := (-(expr362))
  let expr431 := (-(expr364))
  let expr432 := (-(expr366))
  let expr433 := (chi * expr341)
  let expr434 := (chi * expr342)
  let expr435 := (chi * expr343)
  let expr436 := (chi * expr344)
  let expr437 := (chi * expr345)
  let expr438 := (chi * expr346)
  let expr439 := (chi * expr347)
  let expr440 := (chi * expr348)
  let expr441 := (chi * expr349)
  let expr442 := (expr2 * (gamma * expr208))
  let expr443 := (expr2 * (gamma * expr219))
  let expr444 := (expr2 * (gamma * expr230))
  let expr445 := (expr2 * (gamma * expr241))
  let expr446 := (expr2 * (gamma * expr246))
  let expr447 := (expr2 * (gamma * expr251))
  let expr448 := (expr2 * (gamma * expr262))
  let expr449 := (expr2 * (gamma * expr267))
  let expr450 := (expr2 * (gamma * expr272))
  {
    dg_volume_integral_Dx_0 := 0
    dg_volume_integral_Dx_1 := expr30
    dg_volume_integral_Dx_2 := (expr388 + (expr1 * expr1 * expr386 * expr19) + (expr1 * expr13 * expr387 * expr22) +
      (expr1 * expr13 * expr386 * expr24) + (expr1 * expr1 * expr387 * expr27) + expr389)
    dg_volume_integral_Dx_3 := 0
    dg_volume_integral_Dx_4 := (expr392 + (expr13 * expr1 * expr4 * expr16) + (expr1 * expr1 * expr4 * expr19) + (expr1
      * expr1 * expr3 * expr27) + (expr13 * expr1 * expr3 * expr28) + expr393)
    dg_volume_integral_Dx_5 := ((expr1 * expr1 * expr387 * expr4 * expr12) + (expr1 * expr1 * expr386 * expr4 * expr19)
      + (expr1 * expr1 * expr387 * expr3 * expr27) + (expr1 * expr1 * expr386 * expr3 * expr29))
    dg_volume_integral_Dx_6 := 0
    dg_volume_integral_Dx_7 := (expr396 + (expr13 * expr1 * (2 / 5 : Real) * expr16) + expr397 + (expr1 * expr13 * (-1 /
      2 : Real) * expr22) + expr398 + (expr1 * expr13 * (-1 / 2 : Real) * expr24) + expr399 + (expr13 * expr1 * (2 / 5 :
      Real) * expr28) + expr400)
    dg_volume_integral_Dx_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr12) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr19) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr22) + (expr1 * expr13 * expr386 * (-1 / 2 :
      Real) * expr24) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr27) + (expr1 * expr1 * expr386 * (2 / 5 : Real)
      * expr29))
    dg_volume_integral_Dy_0 := 0
    dg_volume_integral_Dy_1 := ((expr1 * expr1 * expr79) + (expr13 * expr1 * expr98) + (expr1 * expr1 * expr117) +
      (expr1 * expr13 * expr136) + (expr13 * expr13 * expr143) + (expr1 * expr13 * expr150) + (expr1 * expr1 * expr169)
      + (expr13 * expr1 * expr176) + (expr1 * expr1 * expr183))
    dg_volume_integral_Dy_2 := ((expr1 * expr1 * expr387 * expr79) + (expr1 * expr1 * expr386 * expr117) + (expr1 *
      expr13 * expr387 * expr136) + (expr1 * expr13 * expr386 * expr150) + (expr1 * expr1 * expr387 * expr169) + (expr1
      * expr1 * expr386 * expr183))
    dg_volume_integral_Dy_3 := 0
    dg_volume_integral_Dy_4 := ((expr1 * expr1 * expr4 * expr79) + (expr13 * expr1 * expr4 * expr98) + (expr1 * expr1 *
      expr4 * expr117) + (expr1 * expr1 * expr3 * expr169) + (expr13 * expr1 * expr3 * expr176) + (expr1 * expr1 * expr3
      * expr183))
    dg_volume_integral_Dy_5 := ((expr1 * expr1 * expr387 * expr4 * expr79) + (expr1 * expr1 * expr386 * expr4 * expr117)
      + (expr1 * expr1 * expr387 * expr3 * expr169) + (expr1 * expr1 * expr386 * expr3 * expr183))
    dg_volume_integral_Dy_6 := 0
    dg_volume_integral_Dy_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr79) + (expr13 * expr1 * (2 / 5 : Real) * expr98) +
      (expr1 * expr1 * (2 / 5 : Real) * expr117) + (expr1 * expr13 * (-1 / 2 : Real) * expr136) + (expr13 * expr13 * (-1
      / 2 : Real) * expr143) + (expr1 * expr13 * (-1 / 2 : Real) * expr150) + (expr1 * expr1 * (2 / 5 : Real) * expr169)
      + (expr13 * expr1 * (2 / 5 : Real) * expr176) + (expr1 * expr1 * (2 / 5 : Real) * expr183))
    dg_volume_integral_Dy_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr79) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr117) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr136) + (expr1 * expr13 * expr386 * (-1 / 2
      : Real) * expr150) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr169) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr183))
    dg_volume_integral_Dz_0 := 0
    dg_volume_integral_Dz_1 := ((expr1 * expr1 * expr209) + (expr13 * expr1 * expr220) + (expr1 * expr1 * expr231) +
      (expr1 * expr13 * expr242) + (expr13 * expr13 * expr247) + (expr1 * expr13 * expr252) + (expr1 * expr1 * expr263)
      + (expr13 * expr1 * expr268) + (expr1 * expr1 * expr273))
    dg_volume_integral_Dz_2 := ((expr1 * expr1 * expr387 * expr209) + (expr1 * expr1 * expr386 * expr231) + (expr1 *
      expr13 * expr387 * expr242) + (expr1 * expr13 * expr386 * expr252) + (expr1 * expr1 * expr387 * expr263) + (expr1
      * expr1 * expr386 * expr273))
    dg_volume_integral_Dz_3 := 0
    dg_volume_integral_Dz_4 := ((expr1 * expr1 * expr4 * expr209) + (expr13 * expr1 * expr4 * expr220) + (expr1 * expr1
      * expr4 * expr231) + (expr1 * expr1 * expr3 * expr263) + (expr13 * expr1 * expr3 * expr268) + (expr1 * expr1 *
      expr3 * expr273))
    dg_volume_integral_Dz_5 := ((expr1 * expr1 * expr387 * expr4 * expr209) + (expr1 * expr1 * expr386 * expr4 *
      expr231) + (expr1 * expr1 * expr387 * expr3 * expr263) + (expr1 * expr1 * expr386 * expr3 * expr273))
    dg_volume_integral_Dz_6 := 0
    dg_volume_integral_Dz_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr209) + (expr13 * expr1 * (2 / 5 : Real) * expr220)
      + (expr1 * expr1 * (2 / 5 : Real) * expr231) + (expr1 * expr13 * (-1 / 2 : Real) * expr242) + (expr13 * expr13 *
      (-1 / 2 : Real) * expr247) + (expr1 * expr13 * (-1 / 2 : Real) * expr252) + (expr1 * expr1 * (2 / 5 : Real) *
      expr263) + (expr13 * expr1 * (2 / 5 : Real) * expr268) + (expr1 * expr1 * (2 / 5 : Real) * expr273))
    dg_volume_integral_Dz_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr209) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr231) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr242) + (expr1 * expr13 * expr386 * (-1 / 2
      : Real) * expr252) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr263) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr273))
    dg_volume_integral_Bx_0 := 0
    dg_volume_integral_Bx_1 := expr298
    dg_volume_integral_Bx_2 := (expr390 + (expr1 * expr1 * expr386 * expr287) + (expr1 * expr13 * expr387 * expr290) +
      (expr1 * expr13 * expr386 * expr292) + (expr1 * expr1 * expr387 * expr295) + expr391)
    dg_volume_integral_Bx_3 := 0
    dg_volume_integral_Bx_4 := (expr394 + (expr13 * expr1 * expr4 * expr284) + (expr1 * expr1 * expr4 * expr287) +
      (expr1 * expr1 * expr3 * expr295) + (expr13 * expr1 * expr3 * expr296) + expr395)
    dg_volume_integral_Bx_5 := ((expr1 * expr1 * expr387 * expr4 * expr281) + (expr1 * expr1 * expr386 * expr4 *
      expr287) + (expr1 * expr1 * expr387 * expr3 * expr295) + (expr1 * expr1 * expr386 * expr3 * expr297))
    dg_volume_integral_Bx_6 := 0
    dg_volume_integral_Bx_7 := (expr401 + (expr13 * expr1 * (2 / 5 : Real) * expr284) + expr402 + (expr1 * expr13 * (-1
      / 2 : Real) * expr290) + expr403 + (expr1 * expr13 * (-1 / 2 : Real) * expr292) + expr404 + (expr13 * expr1 * (2 /
      5 : Real) * expr296) + expr405)
    dg_volume_integral_Bx_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr281) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr287) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr290) + (expr1 * expr13 * expr386 * (-1 / 2
      : Real) * expr292) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr295) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr297))
    dg_volume_integral_By_0 := 0
    dg_volume_integral_By_1 := ((expr1 * expr1 * expr308) + (expr13 * expr1 * expr313) + (expr1 * expr1 * expr318) +
      (expr1 * expr13 * expr323) + (expr13 * expr13 * expr326) + (expr1 * expr13 * expr329) + (expr1 * expr1 * expr334)
      + (expr13 * expr1 * expr337) + (expr1 * expr1 * expr340))
    dg_volume_integral_By_2 := ((expr1 * expr1 * expr387 * expr308) + (expr1 * expr1 * expr386 * expr318) + (expr1 *
      expr13 * expr387 * expr323) + (expr1 * expr13 * expr386 * expr329) + (expr1 * expr1 * expr387 * expr334) + (expr1
      * expr1 * expr386 * expr340))
    dg_volume_integral_By_3 := 0
    dg_volume_integral_By_4 := ((expr1 * expr1 * expr4 * expr308) + (expr13 * expr1 * expr4 * expr313) + (expr1 * expr1
      * expr4 * expr318) + (expr1 * expr1 * expr3 * expr334) + (expr13 * expr1 * expr3 * expr337) + (expr1 * expr1 *
      expr3 * expr340))
    dg_volume_integral_By_5 := ((expr1 * expr1 * expr387 * expr4 * expr308) + (expr1 * expr1 * expr386 * expr4 *
      expr318) + (expr1 * expr1 * expr387 * expr3 * expr334) + (expr1 * expr1 * expr386 * expr3 * expr340))
    dg_volume_integral_By_6 := 0
    dg_volume_integral_By_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr308) + (expr13 * expr1 * (2 / 5 : Real) * expr313)
      + (expr1 * expr1 * (2 / 5 : Real) * expr318) + (expr1 * expr13 * (-1 / 2 : Real) * expr323) + (expr13 * expr13 *
      (-1 / 2 : Real) * expr326) + (expr1 * expr13 * (-1 / 2 : Real) * expr329) + (expr1 * expr1 * (2 / 5 : Real) *
      expr334) + (expr13 * expr1 * (2 / 5 : Real) * expr337) + (expr1 * expr1 * (2 / 5 : Real) * expr340))
    dg_volume_integral_By_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr308) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr318) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr323) + (expr1 * expr13 * expr386 * (-1 / 2
      : Real) * expr329) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr334) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr340))
    dg_volume_integral_Bz_0 := 0
    dg_volume_integral_Bz_1 := ((expr1 * expr1 * expr341) + (expr13 * expr1 * expr342) + (expr1 * expr1 * expr343) +
      (expr1 * expr13 * expr344) + (expr13 * expr13 * expr345) + (expr1 * expr13 * expr346) + (expr1 * expr1 * expr347)
      + (expr13 * expr1 * expr348) + (expr1 * expr1 * expr349))
    dg_volume_integral_Bz_2 := ((expr1 * expr1 * expr387 * expr341) + (expr1 * expr1 * expr386 * expr343) + (expr1 *
      expr13 * expr387 * expr344) + (expr1 * expr13 * expr386 * expr346) + (expr1 * expr1 * expr387 * expr347) + (expr1
      * expr1 * expr386 * expr349))
    dg_volume_integral_Bz_3 := 0
    dg_volume_integral_Bz_4 := ((expr1 * expr1 * expr4 * expr341) + (expr13 * expr1 * expr4 * expr342) + (expr1 * expr1
      * expr4 * expr343) + (expr1 * expr1 * expr3 * expr347) + (expr13 * expr1 * expr3 * expr348) + (expr1 * expr1 *
      expr3 * expr349))
    dg_volume_integral_Bz_5 := ((expr1 * expr1 * expr387 * expr4 * expr341) + (expr1 * expr1 * expr386 * expr4 *
      expr343) + (expr1 * expr1 * expr387 * expr3 * expr347) + (expr1 * expr1 * expr386 * expr3 * expr349))
    dg_volume_integral_Bz_6 := 0
    dg_volume_integral_Bz_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr341) + (expr13 * expr1 * (2 / 5 : Real) * expr342)
      + (expr1 * expr1 * (2 / 5 : Real) * expr343) + (expr1 * expr13 * (-1 / 2 : Real) * expr344) + (expr13 * expr13 *
      (-1 / 2 : Real) * expr345) + (expr1 * expr13 * (-1 / 2 : Real) * expr346) + (expr1 * expr1 * (2 / 5 : Real) *
      expr347) + (expr13 * expr1 * (2 / 5 : Real) * expr348) + (expr1 * expr1 * (2 / 5 : Real) * expr349))
    dg_volume_integral_Bz_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr341) + (expr1 * expr1 * expr386 * (2 / 5
      : Real) * expr343) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr344) + (expr1 * expr13 * expr386 * (-1 / 2
      : Real) * expr346) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr347) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr349))
    dg_volume_integral_phi_0 := 0
    dg_volume_integral_phi_1 := ((expr1 * expr1 * expr351) + (expr13 * expr1 * expr353) + (expr1 * expr1 * expr355) +
      (expr1 * expr13 * expr357) + (expr13 * expr13 * expr359) + (expr1 * expr13 * expr361) + (expr1 * expr1 * expr363)
      + (expr13 * expr1 * expr365) + (expr1 * expr1 * expr367))
    dg_volume_integral_phi_2 := ((expr1 * expr1 * expr387 * expr351) + (expr1 * expr1 * expr386 * expr355) + (expr1 *
      expr13 * expr387 * expr357) + (expr1 * expr13 * expr386 * expr361) + (expr1 * expr1 * expr387 * expr363) + (expr1
      * expr1 * expr386 * expr367))
    dg_volume_integral_phi_3 := 0
    dg_volume_integral_phi_4 := ((expr1 * expr1 * expr4 * expr351) + (expr13 * expr1 * expr4 * expr353) + (expr1 * expr1
      * expr4 * expr355) + (expr1 * expr1 * expr3 * expr363) + (expr13 * expr1 * expr3 * expr365) + (expr1 * expr1 *
      expr3 * expr367))
    dg_volume_integral_phi_5 := ((expr1 * expr1 * expr387 * expr4 * expr351) + (expr1 * expr1 * expr386 * expr4 *
      expr355) + (expr1 * expr1 * expr387 * expr3 * expr363) + (expr1 * expr1 * expr386 * expr3 * expr367))
    dg_volume_integral_phi_6 := 0
    dg_volume_integral_phi_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr351) + (expr13 * expr1 * (2 / 5 : Real) *
      expr353) + (expr1 * expr1 * (2 / 5 : Real) * expr355) + (expr1 * expr13 * (-1 / 2 : Real) * expr357) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr359) + (expr1 * expr13 * (-1 / 2 : Real) * expr361) + (expr1 * expr1 * (2 / 5 :
      Real) * expr363) + (expr13 * expr1 * (2 / 5 : Real) * expr365) + (expr1 * expr1 * (2 / 5 : Real) * expr367))
    dg_volume_integral_phi_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr351) + (expr1 * expr1 * expr386 * (2 /
      5 : Real) * expr355) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr357) + (expr1 * expr13 * expr386 * (-1 /
      2 : Real) * expr361) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr363) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr367))
    dg_volume_integral_psi_0 := 0
    dg_volume_integral_psi_1 := ((expr1 * expr1 * expr369) + (expr13 * expr1 * expr371) + (expr1 * expr1 * expr373) +
      (expr1 * expr13 * expr375) + (expr13 * expr13 * expr377) + (expr1 * expr13 * expr379) + (expr1 * expr1 * expr381)
      + (expr13 * expr1 * expr383) + (expr1 * expr1 * expr385))
    dg_volume_integral_psi_2 := ((expr1 * expr1 * expr387 * expr369) + (expr1 * expr1 * expr386 * expr373) + (expr1 *
      expr13 * expr387 * expr375) + (expr1 * expr13 * expr386 * expr379) + (expr1 * expr1 * expr387 * expr381) + (expr1
      * expr1 * expr386 * expr385))
    dg_volume_integral_psi_3 := 0
    dg_volume_integral_psi_4 := ((expr1 * expr1 * expr4 * expr369) + (expr13 * expr1 * expr4 * expr371) + (expr1 * expr1
      * expr4 * expr373) + (expr1 * expr1 * expr3 * expr381) + (expr13 * expr1 * expr3 * expr383) + (expr1 * expr1 *
      expr3 * expr385))
    dg_volume_integral_psi_5 := ((expr1 * expr1 * expr387 * expr4 * expr369) + (expr1 * expr1 * expr386 * expr4 *
      expr373) + (expr1 * expr1 * expr387 * expr3 * expr381) + (expr1 * expr1 * expr386 * expr3 * expr385))
    dg_volume_integral_psi_6 := 0
    dg_volume_integral_psi_7 := ((expr1 * expr1 * (2 / 5 : Real) * expr369) + (expr13 * expr1 * (2 / 5 : Real) *
      expr371) + (expr1 * expr1 * (2 / 5 : Real) * expr373) + (expr1 * expr13 * (-1 / 2 : Real) * expr375) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr377) + (expr1 * expr13 * (-1 / 2 : Real) * expr379) + (expr1 * expr1 * (2 / 5 :
      Real) * expr381) + (expr13 * expr1 * (2 / 5 : Real) * expr383) + (expr1 * expr1 * (2 / 5 : Real) * expr385))
    dg_volume_integral_psi_8 := ((expr1 * expr1 * expr387 * (2 / 5 : Real) * expr369) + (expr1 * expr1 * expr386 * (2 /
      5 : Real) * expr373) + (expr1 * expr13 * expr387 * (-1 / 2 : Real) * expr375) + (expr1 * expr13 * expr386 * (-1 /
      2 : Real) * expr379) + (expr1 * expr1 * expr387 * (2 / 5 : Real) * expr381) + (expr1 * expr1 * expr386 * (2 / 5 :
      Real) * expr385))
    dg_volume_integral_alpha_0 := 0
    dg_volume_integral_alpha_1 := 0
    dg_volume_integral_alpha_2 := 0
    dg_volume_integral_alpha_3 := 0
    dg_volume_integral_alpha_4 := 0
    dg_volume_integral_alpha_5 := 0
    dg_volume_integral_alpha_6 := 0
    dg_volume_integral_alpha_7 := 0
    dg_volume_integral_alpha_8 := 0
    dg_volume_integral_beta_x_0 := 0
    dg_volume_integral_beta_x_1 := 0
    dg_volume_integral_beta_x_2 := 0
    dg_volume_integral_beta_x_3 := 0
    dg_volume_integral_beta_x_4 := 0
    dg_volume_integral_beta_x_5 := 0
    dg_volume_integral_beta_x_6 := 0
    dg_volume_integral_beta_x_7 := 0
    dg_volume_integral_beta_x_8 := 0
    dg_volume_integral_beta_y_0 := 0
    dg_volume_integral_beta_y_1 := 0
    dg_volume_integral_beta_y_2 := 0
    dg_volume_integral_beta_y_3 := 0
    dg_volume_integral_beta_y_4 := 0
    dg_volume_integral_beta_y_5 := 0
    dg_volume_integral_beta_y_6 := 0
    dg_volume_integral_beta_y_7 := 0
    dg_volume_integral_beta_y_8 := 0
    dg_volume_integral_beta_z_0 := 0
    dg_volume_integral_beta_z_1 := 0
    dg_volume_integral_beta_z_2 := 0
    dg_volume_integral_beta_z_3 := 0
    dg_volume_integral_beta_z_4 := 0
    dg_volume_integral_beta_z_5 := 0
    dg_volume_integral_beta_z_6 := 0
    dg_volume_integral_beta_z_7 := 0
    dg_volume_integral_beta_z_8 := 0
  }

noncomputable def yVolumeIntegralExprs  (C : Coordinates) (P : Parameters) (U_DG : ModalState) : VolumeIntegral :=
  let x := C.x
  let y := C.y
  let Dx_0 := U_DG.dg_state_Dx_0
  let Dx_1 := U_DG.dg_state_Dx_1
  let Dx_2 := U_DG.dg_state_Dx_2
  let Dx_3 := U_DG.dg_state_Dx_3
  let Dx_4 := U_DG.dg_state_Dx_4
  let Dx_5 := U_DG.dg_state_Dx_5
  let Dx_6 := U_DG.dg_state_Dx_6
  let Dx_7 := U_DG.dg_state_Dx_7
  let Dx_8 := U_DG.dg_state_Dx_8
  let Dy_0 := U_DG.dg_state_Dy_0
  let Dy_1 := U_DG.dg_state_Dy_1
  let Dy_2 := U_DG.dg_state_Dy_2
  let Dy_3 := U_DG.dg_state_Dy_3
  let Dy_4 := U_DG.dg_state_Dy_4
  let Dy_5 := U_DG.dg_state_Dy_5
  let Dy_6 := U_DG.dg_state_Dy_6
  let Dy_7 := U_DG.dg_state_Dy_7
  let Dy_8 := U_DG.dg_state_Dy_8
  let Dz_0 := U_DG.dg_state_Dz_0
  let Dz_1 := U_DG.dg_state_Dz_1
  let Dz_2 := U_DG.dg_state_Dz_2
  let Dz_3 := U_DG.dg_state_Dz_3
  let Dz_4 := U_DG.dg_state_Dz_4
  let Dz_5 := U_DG.dg_state_Dz_5
  let Dz_6 := U_DG.dg_state_Dz_6
  let Dz_7 := U_DG.dg_state_Dz_7
  let Dz_8 := U_DG.dg_state_Dz_8
  let Bx_0 := U_DG.dg_state_Bx_0
  let Bx_1 := U_DG.dg_state_Bx_1
  let Bx_2 := U_DG.dg_state_Bx_2
  let Bx_3 := U_DG.dg_state_Bx_3
  let Bx_4 := U_DG.dg_state_Bx_4
  let Bx_5 := U_DG.dg_state_Bx_5
  let Bx_6 := U_DG.dg_state_Bx_6
  let Bx_7 := U_DG.dg_state_Bx_7
  let Bx_8 := U_DG.dg_state_Bx_8
  let By_0 := U_DG.dg_state_By_0
  let By_1 := U_DG.dg_state_By_1
  let By_2 := U_DG.dg_state_By_2
  let By_3 := U_DG.dg_state_By_3
  let By_4 := U_DG.dg_state_By_4
  let By_5 := U_DG.dg_state_By_5
  let By_6 := U_DG.dg_state_By_6
  let By_7 := U_DG.dg_state_By_7
  let By_8 := U_DG.dg_state_By_8
  let Bz_0 := U_DG.dg_state_Bz_0
  let Bz_1 := U_DG.dg_state_Bz_1
  let Bz_2 := U_DG.dg_state_Bz_2
  let Bz_3 := U_DG.dg_state_Bz_3
  let Bz_4 := U_DG.dg_state_Bz_4
  let Bz_5 := U_DG.dg_state_Bz_5
  let Bz_6 := U_DG.dg_state_Bz_6
  let Bz_7 := U_DG.dg_state_Bz_7
  let Bz_8 := U_DG.dg_state_Bz_8
  let phi_0 := U_DG.dg_state_phi_0
  let phi_1 := U_DG.dg_state_phi_1
  let phi_2 := U_DG.dg_state_phi_2
  let phi_3 := U_DG.dg_state_phi_3
  let phi_4 := U_DG.dg_state_phi_4
  let phi_5 := U_DG.dg_state_phi_5
  let phi_6 := U_DG.dg_state_phi_6
  let phi_7 := U_DG.dg_state_phi_7
  let phi_8 := U_DG.dg_state_phi_8
  let psi_0 := U_DG.dg_state_psi_0
  let psi_1 := U_DG.dg_state_psi_1
  let psi_2 := U_DG.dg_state_psi_2
  let psi_3 := U_DG.dg_state_psi_3
  let psi_4 := U_DG.dg_state_psi_4
  let psi_5 := U_DG.dg_state_psi_5
  let psi_6 := U_DG.dg_state_psi_6
  let psi_7 := U_DG.dg_state_psi_7
  let psi_8 := U_DG.dg_state_psi_8
  let alpha_0 := U_DG.dg_state_alpha_0
  let alpha_1 := U_DG.dg_state_alpha_1
  let alpha_2 := U_DG.dg_state_alpha_2
  let alpha_3 := U_DG.dg_state_alpha_3
  let alpha_4 := U_DG.dg_state_alpha_4
  let alpha_5 := U_DG.dg_state_alpha_5
  let alpha_6 := U_DG.dg_state_alpha_6
  let alpha_7 := U_DG.dg_state_alpha_7
  let alpha_8 := U_DG.dg_state_alpha_8
  let beta_x_0 := U_DG.dg_state_beta_x_0
  let beta_x_1 := U_DG.dg_state_beta_x_1
  let beta_x_2 := U_DG.dg_state_beta_x_2
  let beta_x_3 := U_DG.dg_state_beta_x_3
  let beta_x_4 := U_DG.dg_state_beta_x_4
  let beta_x_5 := U_DG.dg_state_beta_x_5
  let beta_x_6 := U_DG.dg_state_beta_x_6
  let beta_x_7 := U_DG.dg_state_beta_x_7
  let beta_x_8 := U_DG.dg_state_beta_x_8
  let beta_y_0 := U_DG.dg_state_beta_y_0
  let beta_y_1 := U_DG.dg_state_beta_y_1
  let beta_y_2 := U_DG.dg_state_beta_y_2
  let beta_y_3 := U_DG.dg_state_beta_y_3
  let beta_y_4 := U_DG.dg_state_beta_y_4
  let beta_y_5 := U_DG.dg_state_beta_y_5
  let beta_y_6 := U_DG.dg_state_beta_y_6
  let beta_y_7 := U_DG.dg_state_beta_y_7
  let beta_y_8 := U_DG.dg_state_beta_y_8
  let beta_z_0 := U_DG.dg_state_beta_z_0
  let beta_z_1 := U_DG.dg_state_beta_z_1
  let beta_z_2 := U_DG.dg_state_beta_z_2
  let beta_z_3 := U_DG.dg_state_beta_z_3
  let beta_z_4 := U_DG.dg_state_beta_z_4
  let beta_z_5 := U_DG.dg_state_beta_z_5
  let beta_z_6 := U_DG.dg_state_beta_z_6
  let beta_z_7 := U_DG.dg_state_beta_z_7
  let beta_z_8 := U_DG.dg_state_beta_z_8
  let c := P.c
  let chi := P.chi
  let gamma := P.gamma
  let expr1 := (5 / 9)
  let expr2 := (c * c)
  let expr3 := (Real.sqrt (3 / 5))
  let expr4 := (-(expr3))
  let expr5 := (expr4 * phi_1)
  let expr6 := ((2 / 5 : Real) * phi_2)
  let expr7 := (expr4 * phi_3)
  let expr8 := ((2 / 5 : Real) * expr4 * phi_5)
  let expr9 := ((2 / 5 : Real) * phi_6)
  let expr10 := (expr4 * (2 / 5 : Real) * phi_7)
  let expr11 := ((2 / 5 : Real) * (2 / 5 : Real) * phi_8)
  let expr12 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr7 + (expr4 * expr4 * phi_4) + expr8 + expr9 + expr10 +
    expr11)))
  let expr13 := (8 / 9)
  let expr14 := ((-1 / 2 : Real) * phi_2)
  let expr15 := ((-1 / 2 : Real) * (2 / 5 : Real) * phi_8)
  let expr16 := (expr2 * (chi * (phi_0 + expr14 + expr7 + ((-1 / 2 : Real) * expr4 * phi_5) + expr9 + expr15)))
  let expr17 := (expr3 * phi_1)
  let expr18 := (expr3 * (2 / 5 : Real) * phi_7)
  let expr19 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr7 + (expr3 * expr4 * phi_4) + expr8 + expr9 + expr18 +
    expr11)))
  let expr20 := ((-1 / 2 : Real) * phi_6)
  let expr21 := ((2 / 5 : Real) * (-1 / 2 : Real) * phi_8)
  let expr22 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr20 + (expr4 * (-1 / 2 : Real) * phi_7) + expr21)))
  let expr23 := (expr2 * (chi * (phi_0 + expr14 + expr20 + ((-1 / 2 : Real) * (-1 / 2 : Real) * phi_8))))
  let expr24 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr20 + (expr3 * (-1 / 2 : Real) * phi_7) + expr21)))
  let expr25 := (expr3 * phi_3)
  let expr26 := ((2 / 5 : Real) * expr3 * phi_5)
  let expr27 := (expr2 * (chi * (phi_0 + expr5 + expr6 + expr25 + (expr4 * expr3 * phi_4) + expr26 + expr9 + expr10 +
    expr11)))
  let expr28 := (expr2 * (chi * (phi_0 + expr14 + expr25 + ((-1 / 2 : Real) * expr3 * phi_5) + expr9 + expr15)))
  let expr29 := (expr2 * (chi * (phi_0 + expr17 + expr6 + expr25 + (expr3 * expr3 * phi_4) + expr26 + expr9 + expr18 +
    expr11)))
  let expr30 := ((expr1 * expr1 * expr12) + (expr13 * expr1 * expr16) + (expr1 * expr1 * expr19) + (expr1 * expr13 *
    expr22) + (expr13 * expr13 * expr23) + (expr1 * expr13 * expr24) + (expr1 * expr1 * expr27) + (expr13 * expr1 *
    expr28) + (expr1 * expr1 * expr29))
  let expr31 := (expr4 * alpha_1)
  let expr32 := ((2 / 5 : Real) * alpha_2)
  let expr33 := (expr4 * alpha_3)
  let expr34 := ((2 / 5 : Real) * expr4 * alpha_5)
  let expr35 := ((2 / 5 : Real) * alpha_6)
  let expr36 := (expr4 * (2 / 5 : Real) * alpha_7)
  let expr37 := ((2 / 5 : Real) * (2 / 5 : Real) * alpha_8)
  let expr38 := (alpha_0 + expr31 + expr32 + expr33 + (expr4 * expr4 * alpha_4) + expr34 + expr35 + expr36 + expr37)
  let expr39 := (expr4 * Bz_1)
  let expr40 := ((2 / 5 : Real) * Bz_2)
  let expr41 := (expr4 * Bz_3)
  let expr42 := ((2 / 5 : Real) * expr4 * Bz_5)
  let expr43 := ((2 / 5 : Real) * Bz_6)
  let expr44 := (expr4 * (2 / 5 : Real) * Bz_7)
  let expr45 := ((2 / 5 : Real) * (2 / 5 : Real) * Bz_8)
  let expr46 := (Bz_0 + expr39 + expr40 + expr41 + (expr4 * expr4 * Bz_4) + expr42 + expr43 + expr44 + expr45)
  let expr47 := (expr4 * beta_x_1)
  let expr48 := ((2 / 5 : Real) * beta_x_2)
  let expr49 := (expr4 * beta_x_3)
  let expr50 := ((2 / 5 : Real) * expr4 * beta_x_5)
  let expr51 := ((2 / 5 : Real) * beta_x_6)
  let expr52 := (expr4 * (2 / 5 : Real) * beta_x_7)
  let expr53 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_x_8)
  let expr54 := (beta_x_0 + expr47 + expr48 + expr49 + (expr4 * expr4 * beta_x_4) + expr50 + expr51 + expr52 + expr53)
  let expr55 := (expr4 * Dy_1)
  let expr56 := ((2 / 5 : Real) * Dy_2)
  let expr57 := (expr4 * Dy_3)
  let expr58 := ((2 / 5 : Real) * expr4 * Dy_5)
  let expr59 := ((2 / 5 : Real) * Dy_6)
  let expr60 := (expr4 * (2 / 5 : Real) * Dy_7)
  let expr61 := ((2 / 5 : Real) * (2 / 5 : Real) * Dy_8)
  let expr62 := (Dy_0 + expr55 + expr56 + expr57 + (expr4 * expr4 * Dy_4) + expr58 + expr59 + expr60 + expr61)
  let expr63 := (expr4 * beta_y_1)
  let expr64 := ((2 / 5 : Real) * beta_y_2)
  let expr65 := (expr4 * beta_y_3)
  let expr66 := ((2 / 5 : Real) * expr4 * beta_y_5)
  let expr67 := ((2 / 5 : Real) * beta_y_6)
  let expr68 := (expr4 * (2 / 5 : Real) * beta_y_7)
  let expr69 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_y_8)
  let expr70 := (beta_y_0 + expr63 + expr64 + expr65 + (expr4 * expr4 * beta_y_4) + expr66 + expr67 + expr68 + expr69)
  let expr71 := (expr4 * Dx_1)
  let expr72 := ((2 / 5 : Real) * Dx_2)
  let expr73 := (expr4 * Dx_3)
  let expr74 := ((2 / 5 : Real) * expr4 * Dx_5)
  let expr75 := ((2 / 5 : Real) * Dx_6)
  let expr76 := (expr4 * (2 / 5 : Real) * Dx_7)
  let expr77 := ((2 / 5 : Real) * (2 / 5 : Real) * Dx_8)
  let expr78 := (Dx_0 + expr71 + expr72 + expr73 + (expr4 * expr4 * Dx_4) + expr74 + expr75 + expr76 + expr77)
  let expr79 := (expr2 * ((expr38 * expr46) - ((expr54 * expr62) - (expr70 * expr78))))
  let expr80 := ((-1 / 2 : Real) * alpha_2)
  let expr81 := ((-1 / 2 : Real) * (2 / 5 : Real) * alpha_8)
  let expr82 := (alpha_0 + expr80 + expr33 + ((-1 / 2 : Real) * expr4 * alpha_5) + expr35 + expr81)
  let expr83 := ((-1 / 2 : Real) * Bz_2)
  let expr84 := ((-1 / 2 : Real) * (2 / 5 : Real) * Bz_8)
  let expr85 := (Bz_0 + expr83 + expr41 + ((-1 / 2 : Real) * expr4 * Bz_5) + expr43 + expr84)
  let expr86 := ((-1 / 2 : Real) * beta_x_2)
  let expr87 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_x_8)
  let expr88 := (beta_x_0 + expr86 + expr49 + ((-1 / 2 : Real) * expr4 * beta_x_5) + expr51 + expr87)
  let expr89 := ((-1 / 2 : Real) * Dy_2)
  let expr90 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dy_8)
  let expr91 := (Dy_0 + expr89 + expr57 + ((-1 / 2 : Real) * expr4 * Dy_5) + expr59 + expr90)
  let expr92 := ((-1 / 2 : Real) * beta_y_2)
  let expr93 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_y_8)
  let expr94 := (beta_y_0 + expr92 + expr65 + ((-1 / 2 : Real) * expr4 * beta_y_5) + expr67 + expr93)
  let expr95 := ((-1 / 2 : Real) * Dx_2)
  let expr96 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dx_8)
  let expr97 := (Dx_0 + expr95 + expr73 + ((-1 / 2 : Real) * expr4 * Dx_5) + expr75 + expr96)
  let expr98 := (expr2 * ((expr82 * expr85) - ((expr88 * expr91) - (expr94 * expr97))))
  let expr99 := (expr3 * alpha_1)
  let expr100 := (expr3 * (2 / 5 : Real) * alpha_7)
  let expr101 := (alpha_0 + expr99 + expr32 + expr33 + (expr3 * expr4 * alpha_4) + expr34 + expr35 + expr100 + expr37)
  let expr102 := (expr3 * Bz_1)
  let expr103 := (expr3 * (2 / 5 : Real) * Bz_7)
  let expr104 := (Bz_0 + expr102 + expr40 + expr41 + (expr3 * expr4 * Bz_4) + expr42 + expr43 + expr103 + expr45)
  let expr105 := (expr3 * beta_x_1)
  let expr106 := (expr3 * (2 / 5 : Real) * beta_x_7)
  let expr107 := (beta_x_0 + expr105 + expr48 + expr49 + (expr3 * expr4 * beta_x_4) + expr50 + expr51 + expr106 +
    expr53)
  let expr108 := (expr3 * Dy_1)
  let expr109 := (expr3 * (2 / 5 : Real) * Dy_7)
  let expr110 := (Dy_0 + expr108 + expr56 + expr57 + (expr3 * expr4 * Dy_4) + expr58 + expr59 + expr109 + expr61)
  let expr111 := (expr3 * beta_y_1)
  let expr112 := (expr3 * (2 / 5 : Real) * beta_y_7)
  let expr113 := (beta_y_0 + expr111 + expr64 + expr65 + (expr3 * expr4 * beta_y_4) + expr66 + expr67 + expr112 +
    expr69)
  let expr114 := (expr3 * Dx_1)
  let expr115 := (expr3 * (2 / 5 : Real) * Dx_7)
  let expr116 := (Dx_0 + expr114 + expr72 + expr73 + (expr3 * expr4 * Dx_4) + expr74 + expr75 + expr115 + expr77)
  let expr117 := (expr2 * ((expr101 * expr104) - ((expr107 * expr110) - (expr113 * expr116))))
  let expr118 := ((-1 / 2 : Real) * alpha_6)
  let expr119 := ((2 / 5 : Real) * (-1 / 2 : Real) * alpha_8)
  let expr120 := (alpha_0 + expr31 + expr32 + expr118 + (expr4 * (-1 / 2 : Real) * alpha_7) + expr119)
  let expr121 := ((-1 / 2 : Real) * Bz_6)
  let expr122 := ((2 / 5 : Real) * (-1 / 2 : Real) * Bz_8)
  let expr123 := (Bz_0 + expr39 + expr40 + expr121 + (expr4 * (-1 / 2 : Real) * Bz_7) + expr122)
  let expr124 := ((-1 / 2 : Real) * beta_x_6)
  let expr125 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_x_8)
  let expr126 := (beta_x_0 + expr47 + expr48 + expr124 + (expr4 * (-1 / 2 : Real) * beta_x_7) + expr125)
  let expr127 := ((-1 / 2 : Real) * Dy_6)
  let expr128 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dy_8)
  let expr129 := (Dy_0 + expr55 + expr56 + expr127 + (expr4 * (-1 / 2 : Real) * Dy_7) + expr128)
  let expr130 := ((-1 / 2 : Real) * beta_y_6)
  let expr131 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_y_8)
  let expr132 := (beta_y_0 + expr63 + expr64 + expr130 + (expr4 * (-1 / 2 : Real) * beta_y_7) + expr131)
  let expr133 := ((-1 / 2 : Real) * Dx_6)
  let expr134 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dx_8)
  let expr135 := (Dx_0 + expr71 + expr72 + expr133 + (expr4 * (-1 / 2 : Real) * Dx_7) + expr134)
  let expr136 := (expr2 * ((expr120 * expr123) - ((expr126 * expr129) - (expr132 * expr135))))
  let expr137 := (alpha_0 + expr80 + expr118 + ((-1 / 2 : Real) * (-1 / 2 : Real) * alpha_8))
  let expr138 := (Bz_0 + expr83 + expr121 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Bz_8))
  let expr139 := (beta_x_0 + expr86 + expr124 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_x_8))
  let expr140 := (Dy_0 + expr89 + expr127 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dy_8))
  let expr141 := (beta_y_0 + expr92 + expr130 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_y_8))
  let expr142 := (Dx_0 + expr95 + expr133 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dx_8))
  let expr143 := (expr2 * ((expr137 * expr138) - ((expr139 * expr140) - (expr141 * expr142))))
  let expr144 := (alpha_0 + expr99 + expr32 + expr118 + (expr3 * (-1 / 2 : Real) * alpha_7) + expr119)
  let expr145 := (Bz_0 + expr102 + expr40 + expr121 + (expr3 * (-1 / 2 : Real) * Bz_7) + expr122)
  let expr146 := (beta_x_0 + expr105 + expr48 + expr124 + (expr3 * (-1 / 2 : Real) * beta_x_7) + expr125)
  let expr147 := (Dy_0 + expr108 + expr56 + expr127 + (expr3 * (-1 / 2 : Real) * Dy_7) + expr128)
  let expr148 := (beta_y_0 + expr111 + expr64 + expr130 + (expr3 * (-1 / 2 : Real) * beta_y_7) + expr131)
  let expr149 := (Dx_0 + expr114 + expr72 + expr133 + (expr3 * (-1 / 2 : Real) * Dx_7) + expr134)
  let expr150 := (expr2 * ((expr144 * expr145) - ((expr146 * expr147) - (expr148 * expr149))))
  let expr151 := (expr3 * alpha_3)
  let expr152 := ((2 / 5 : Real) * expr3 * alpha_5)
  let expr153 := (alpha_0 + expr31 + expr32 + expr151 + (expr4 * expr3 * alpha_4) + expr152 + expr35 + expr36 + expr37)
  let expr154 := (expr3 * Bz_3)
  let expr155 := ((2 / 5 : Real) * expr3 * Bz_5)
  let expr156 := (Bz_0 + expr39 + expr40 + expr154 + (expr4 * expr3 * Bz_4) + expr155 + expr43 + expr44 + expr45)
  let expr157 := (expr3 * beta_x_3)
  let expr158 := ((2 / 5 : Real) * expr3 * beta_x_5)
  let expr159 := (beta_x_0 + expr47 + expr48 + expr157 + (expr4 * expr3 * beta_x_4) + expr158 + expr51 + expr52 +
    expr53)
  let expr160 := (expr3 * Dy_3)
  let expr161 := ((2 / 5 : Real) * expr3 * Dy_5)
  let expr162 := (Dy_0 + expr55 + expr56 + expr160 + (expr4 * expr3 * Dy_4) + expr161 + expr59 + expr60 + expr61)
  let expr163 := (expr3 * beta_y_3)
  let expr164 := ((2 / 5 : Real) * expr3 * beta_y_5)
  let expr165 := (beta_y_0 + expr63 + expr64 + expr163 + (expr4 * expr3 * beta_y_4) + expr164 + expr67 + expr68 +
    expr69)
  let expr166 := (expr3 * Dx_3)
  let expr167 := ((2 / 5 : Real) * expr3 * Dx_5)
  let expr168 := (Dx_0 + expr71 + expr72 + expr166 + (expr4 * expr3 * Dx_4) + expr167 + expr75 + expr76 + expr77)
  let expr169 := (expr2 * ((expr153 * expr156) - ((expr159 * expr162) - (expr165 * expr168))))
  let expr170 := (alpha_0 + expr80 + expr151 + ((-1 / 2 : Real) * expr3 * alpha_5) + expr35 + expr81)
  let expr171 := (Bz_0 + expr83 + expr154 + ((-1 / 2 : Real) * expr3 * Bz_5) + expr43 + expr84)
  let expr172 := (beta_x_0 + expr86 + expr157 + ((-1 / 2 : Real) * expr3 * beta_x_5) + expr51 + expr87)
  let expr173 := (Dy_0 + expr89 + expr160 + ((-1 / 2 : Real) * expr3 * Dy_5) + expr59 + expr90)
  let expr174 := (beta_y_0 + expr92 + expr163 + ((-1 / 2 : Real) * expr3 * beta_y_5) + expr67 + expr93)
  let expr175 := (Dx_0 + expr95 + expr166 + ((-1 / 2 : Real) * expr3 * Dx_5) + expr75 + expr96)
  let expr176 := (expr2 * ((expr170 * expr171) - ((expr172 * expr173) - (expr174 * expr175))))
  let expr177 := (alpha_0 + expr99 + expr32 + expr151 + (expr3 * expr3 * alpha_4) + expr152 + expr35 + expr100 + expr37)
  let expr178 := (Bz_0 + expr102 + expr40 + expr154 + (expr3 * expr3 * Bz_4) + expr155 + expr43 + expr103 + expr45)
  let expr179 := (beta_x_0 + expr105 + expr48 + expr157 + (expr3 * expr3 * beta_x_4) + expr158 + expr51 + expr106 +
    expr53)
  let expr180 := (Dy_0 + expr108 + expr56 + expr160 + (expr3 * expr3 * Dy_4) + expr161 + expr59 + expr109 + expr61)
  let expr181 := (beta_y_0 + expr111 + expr64 + expr163 + (expr3 * expr3 * beta_y_4) + expr164 + expr67 + expr112 +
    expr69)
  let expr182 := (Dx_0 + expr114 + expr72 + expr166 + (expr3 * expr3 * Dx_4) + expr167 + expr75 + expr115 + expr77)
  let expr183 := (expr2 * ((expr177 * expr178) - ((expr179 * expr180) - (expr181 * expr182))))
  let expr184 := (expr4 * By_1)
  let expr185 := ((2 / 5 : Real) * By_2)
  let expr186 := (expr4 * By_3)
  let expr187 := ((2 / 5 : Real) * expr4 * By_5)
  let expr188 := ((2 / 5 : Real) * By_6)
  let expr189 := (expr4 * (2 / 5 : Real) * By_7)
  let expr190 := ((2 / 5 : Real) * (2 / 5 : Real) * By_8)
  let expr191 := (By_0 + expr184 + expr185 + expr186 + (expr4 * expr4 * By_4) + expr187 + expr188 + expr189 + expr190)
  let expr192 := (expr4 * Dz_1)
  let expr193 := ((2 / 5 : Real) * Dz_2)
  let expr194 := (expr4 * Dz_3)
  let expr195 := ((2 / 5 : Real) * expr4 * Dz_5)
  let expr196 := ((2 / 5 : Real) * Dz_6)
  let expr197 := (expr4 * (2 / 5 : Real) * Dz_7)
  let expr198 := ((2 / 5 : Real) * (2 / 5 : Real) * Dz_8)
  let expr199 := (Dz_0 + expr192 + expr193 + expr194 + (expr4 * expr4 * Dz_4) + expr195 + expr196 + expr197 + expr198)
  let expr200 := (expr4 * beta_z_1)
  let expr201 := ((2 / 5 : Real) * beta_z_2)
  let expr202 := (expr4 * beta_z_3)
  let expr203 := ((2 / 5 : Real) * expr4 * beta_z_5)
  let expr204 := ((2 / 5 : Real) * beta_z_6)
  let expr205 := (expr4 * (2 / 5 : Real) * beta_z_7)
  let expr206 := ((2 / 5 : Real) * (2 / 5 : Real) * beta_z_8)
  let expr207 := (beta_z_0 + expr200 + expr201 + expr202 + (expr4 * expr4 * beta_z_4) + expr203 + expr204 + expr205 +
    expr206)
  let expr208 := ((expr38 * expr191) + (-(((expr54 * expr199) - (expr207 * expr78)))))
  let expr209 := (-((expr2 * expr208)))
  let expr210 := ((-1 / 2 : Real) * By_2)
  let expr211 := ((-1 / 2 : Real) * (2 / 5 : Real) * By_8)
  let expr212 := (By_0 + expr210 + expr186 + ((-1 / 2 : Real) * expr4 * By_5) + expr188 + expr211)
  let expr213 := ((-1 / 2 : Real) * Dz_2)
  let expr214 := ((-1 / 2 : Real) * (2 / 5 : Real) * Dz_8)
  let expr215 := (Dz_0 + expr213 + expr194 + ((-1 / 2 : Real) * expr4 * Dz_5) + expr196 + expr214)
  let expr216 := ((-1 / 2 : Real) * beta_z_2)
  let expr217 := ((-1 / 2 : Real) * (2 / 5 : Real) * beta_z_8)
  let expr218 := (beta_z_0 + expr216 + expr202 + ((-1 / 2 : Real) * expr4 * beta_z_5) + expr204 + expr217)
  let expr219 := ((expr82 * expr212) + (-(((expr88 * expr215) - (expr218 * expr97)))))
  let expr220 := (-((expr2 * expr219)))
  let expr221 := (expr3 * By_1)
  let expr222 := (expr3 * (2 / 5 : Real) * By_7)
  let expr223 := (By_0 + expr221 + expr185 + expr186 + (expr3 * expr4 * By_4) + expr187 + expr188 + expr222 + expr190)
  let expr224 := (expr3 * Dz_1)
  let expr225 := (expr3 * (2 / 5 : Real) * Dz_7)
  let expr226 := (Dz_0 + expr224 + expr193 + expr194 + (expr3 * expr4 * Dz_4) + expr195 + expr196 + expr225 + expr198)
  let expr227 := (expr3 * beta_z_1)
  let expr228 := (expr3 * (2 / 5 : Real) * beta_z_7)
  let expr229 := (beta_z_0 + expr227 + expr201 + expr202 + (expr3 * expr4 * beta_z_4) + expr203 + expr204 + expr228 +
    expr206)
  let expr230 := ((expr101 * expr223) + (-(((expr107 * expr226) - (expr229 * expr116)))))
  let expr231 := (-((expr2 * expr230)))
  let expr232 := ((-1 / 2 : Real) * By_6)
  let expr233 := ((2 / 5 : Real) * (-1 / 2 : Real) * By_8)
  let expr234 := (By_0 + expr184 + expr185 + expr232 + (expr4 * (-1 / 2 : Real) * By_7) + expr233)
  let expr235 := ((-1 / 2 : Real) * Dz_6)
  let expr236 := ((2 / 5 : Real) * (-1 / 2 : Real) * Dz_8)
  let expr237 := (Dz_0 + expr192 + expr193 + expr235 + (expr4 * (-1 / 2 : Real) * Dz_7) + expr236)
  let expr238 := ((-1 / 2 : Real) * beta_z_6)
  let expr239 := ((2 / 5 : Real) * (-1 / 2 : Real) * beta_z_8)
  let expr240 := (beta_z_0 + expr200 + expr201 + expr238 + (expr4 * (-1 / 2 : Real) * beta_z_7) + expr239)
  let expr241 := ((expr120 * expr234) + (-(((expr126 * expr237) - (expr240 * expr135)))))
  let expr242 := (-((expr2 * expr241)))
  let expr243 := (By_0 + expr210 + expr232 + ((-1 / 2 : Real) * (-1 / 2 : Real) * By_8))
  let expr244 := (Dz_0 + expr213 + expr235 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Dz_8))
  let expr245 := (beta_z_0 + expr216 + expr238 + ((-1 / 2 : Real) * (-1 / 2 : Real) * beta_z_8))
  let expr246 := ((expr137 * expr243) + (-(((expr139 * expr244) - (expr245 * expr142)))))
  let expr247 := (-((expr2 * expr246)))
  let expr248 := (By_0 + expr221 + expr185 + expr232 + (expr3 * (-1 / 2 : Real) * By_7) + expr233)
  let expr249 := (Dz_0 + expr224 + expr193 + expr235 + (expr3 * (-1 / 2 : Real) * Dz_7) + expr236)
  let expr250 := (beta_z_0 + expr227 + expr201 + expr238 + (expr3 * (-1 / 2 : Real) * beta_z_7) + expr239)
  let expr251 := ((expr144 * expr248) + (-(((expr146 * expr249) - (expr250 * expr149)))))
  let expr252 := (-((expr2 * expr251)))
  let expr253 := (expr3 * By_3)
  let expr254 := ((2 / 5 : Real) * expr3 * By_5)
  let expr255 := (By_0 + expr184 + expr185 + expr253 + (expr4 * expr3 * By_4) + expr254 + expr188 + expr189 + expr190)
  let expr256 := (expr3 * Dz_3)
  let expr257 := ((2 / 5 : Real) * expr3 * Dz_5)
  let expr258 := (Dz_0 + expr192 + expr193 + expr256 + (expr4 * expr3 * Dz_4) + expr257 + expr196 + expr197 + expr198)
  let expr259 := (expr3 * beta_z_3)
  let expr260 := ((2 / 5 : Real) * expr3 * beta_z_5)
  let expr261 := (beta_z_0 + expr200 + expr201 + expr259 + (expr4 * expr3 * beta_z_4) + expr260 + expr204 + expr205 +
    expr206)
  let expr262 := ((expr153 * expr255) + (-(((expr159 * expr258) - (expr261 * expr168)))))
  let expr263 := (-((expr2 * expr262)))
  let expr264 := (By_0 + expr210 + expr253 + ((-1 / 2 : Real) * expr3 * By_5) + expr188 + expr211)
  let expr265 := (Dz_0 + expr213 + expr256 + ((-1 / 2 : Real) * expr3 * Dz_5) + expr196 + expr214)
  let expr266 := (beta_z_0 + expr216 + expr259 + ((-1 / 2 : Real) * expr3 * beta_z_5) + expr204 + expr217)
  let expr267 := ((expr170 * expr264) + (-(((expr172 * expr265) - (expr266 * expr175)))))
  let expr268 := (-((expr2 * expr267)))
  let expr269 := (By_0 + expr221 + expr185 + expr253 + (expr3 * expr3 * By_4) + expr254 + expr188 + expr222 + expr190)
  let expr270 := (Dz_0 + expr224 + expr193 + expr256 + (expr3 * expr3 * Dz_4) + expr257 + expr196 + expr225 + expr198)
  let expr271 := (beta_z_0 + expr227 + expr201 + expr259 + (expr3 * expr3 * beta_z_4) + expr260 + expr204 + expr228 +
    expr206)
  let expr272 := ((expr177 * expr269) + (-(((expr179 * expr270) - (expr271 * expr182)))))
  let expr273 := (-((expr2 * expr272)))
  let expr274 := (expr4 * psi_1)
  let expr275 := ((2 / 5 : Real) * psi_2)
  let expr276 := (expr4 * psi_3)
  let expr277 := ((2 / 5 : Real) * expr4 * psi_5)
  let expr278 := ((2 / 5 : Real) * psi_6)
  let expr279 := (expr4 * (2 / 5 : Real) * psi_7)
  let expr280 := ((2 / 5 : Real) * (2 / 5 : Real) * psi_8)
  let expr281 := (gamma * (psi_0 + expr274 + expr275 + expr276 + (expr4 * expr4 * psi_4) + expr277 + expr278 + expr279 +
    expr280))
  let expr282 := ((-1 / 2 : Real) * psi_2)
  let expr283 := ((-1 / 2 : Real) * (2 / 5 : Real) * psi_8)
  let expr284 := (gamma * (psi_0 + expr282 + expr276 + ((-1 / 2 : Real) * expr4 * psi_5) + expr278 + expr283))
  let expr285 := (expr3 * psi_1)
  let expr286 := (expr3 * (2 / 5 : Real) * psi_7)
  let expr287 := (gamma * (psi_0 + expr285 + expr275 + expr276 + (expr3 * expr4 * psi_4) + expr277 + expr278 + expr286 +
    expr280))
  let expr288 := ((-1 / 2 : Real) * psi_6)
  let expr289 := ((2 / 5 : Real) * (-1 / 2 : Real) * psi_8)
  let expr290 := (gamma * (psi_0 + expr274 + expr275 + expr288 + (expr4 * (-1 / 2 : Real) * psi_7) + expr289))
  let expr291 := (gamma * (psi_0 + expr282 + expr288 + ((-1 / 2 : Real) * (-1 / 2 : Real) * psi_8)))
  let expr292 := (gamma * (psi_0 + expr285 + expr275 + expr288 + (expr3 * (-1 / 2 : Real) * psi_7) + expr289))
  let expr293 := (expr3 * psi_3)
  let expr294 := ((2 / 5 : Real) * expr3 * psi_5)
  let expr295 := (gamma * (psi_0 + expr274 + expr275 + expr293 + (expr4 * expr3 * psi_4) + expr294 + expr278 + expr279 +
    expr280))
  let expr296 := (gamma * (psi_0 + expr282 + expr293 + ((-1 / 2 : Real) * expr3 * psi_5) + expr278 + expr283))
  let expr297 := (gamma * (psi_0 + expr285 + expr275 + expr293 + (expr3 * expr3 * psi_4) + expr294 + expr278 + expr286 +
    expr280))
  let expr298 := ((expr1 * expr1 * expr281) + (expr13 * expr1 * expr284) + (expr1 * expr1 * expr287) + (expr1 * expr13 *
    expr290) + (expr13 * expr13 * expr291) + (expr1 * expr13 * expr292) + (expr1 * expr1 * expr295) + (expr13 * expr1 *
    expr296) + (expr1 * expr1 * expr297))
  let expr299 := (expr4 * Bx_1)
  let expr300 := ((2 / 5 : Real) * Bx_2)
  let expr301 := (expr4 * Bx_3)
  let expr302 := ((2 / 5 : Real) * expr4 * Bx_5)
  let expr303 := ((2 / 5 : Real) * Bx_6)
  let expr304 := (expr4 * (2 / 5 : Real) * Bx_7)
  let expr305 := ((2 / 5 : Real) * (2 / 5 : Real) * Bx_8)
  let expr306 := (Bx_0 + expr299 + expr300 + expr301 + (expr4 * expr4 * Bx_4) + expr302 + expr303 + expr304 + expr305)
  let expr307 := ((expr38 * expr199) + (-(((expr54 * expr191) - (expr70 * expr306)))))
  let expr308 := (-(expr307))
  let expr309 := ((-1 / 2 : Real) * Bx_2)
  let expr310 := ((-1 / 2 : Real) * (2 / 5 : Real) * Bx_8)
  let expr311 := (Bx_0 + expr309 + expr301 + ((-1 / 2 : Real) * expr4 * Bx_5) + expr303 + expr310)
  let expr312 := ((expr82 * expr215) + (-(((expr88 * expr212) - (expr94 * expr311)))))
  let expr313 := (-(expr312))
  let expr314 := (expr3 * Bx_1)
  let expr315 := (expr3 * (2 / 5 : Real) * Bx_7)
  let expr316 := (Bx_0 + expr314 + expr300 + expr301 + (expr3 * expr4 * Bx_4) + expr302 + expr303 + expr315 + expr305)
  let expr317 := ((expr101 * expr226) + (-(((expr107 * expr223) - (expr113 * expr316)))))
  let expr318 := (-(expr317))
  let expr319 := ((-1 / 2 : Real) * Bx_6)
  let expr320 := ((2 / 5 : Real) * (-1 / 2 : Real) * Bx_8)
  let expr321 := (Bx_0 + expr299 + expr300 + expr319 + (expr4 * (-1 / 2 : Real) * Bx_7) + expr320)
  let expr322 := ((expr120 * expr237) + (-(((expr126 * expr234) - (expr132 * expr321)))))
  let expr323 := (-(expr322))
  let expr324 := (Bx_0 + expr309 + expr319 + ((-1 / 2 : Real) * (-1 / 2 : Real) * Bx_8))
  let expr325 := ((expr137 * expr244) + (-(((expr139 * expr243) - (expr141 * expr324)))))
  let expr326 := (-(expr325))
  let expr327 := (Bx_0 + expr314 + expr300 + expr319 + (expr3 * (-1 / 2 : Real) * Bx_7) + expr320)
  let expr328 := ((expr144 * expr249) + (-(((expr146 * expr248) - (expr148 * expr327)))))
  let expr329 := (-(expr328))
  let expr330 := (expr3 * Bx_3)
  let expr331 := ((2 / 5 : Real) * expr3 * Bx_5)
  let expr332 := (Bx_0 + expr299 + expr300 + expr330 + (expr4 * expr3 * Bx_4) + expr331 + expr303 + expr304 + expr305)
  let expr333 := ((expr153 * expr258) + (-(((expr159 * expr255) - (expr165 * expr332)))))
  let expr334 := (-(expr333))
  let expr335 := (Bx_0 + expr309 + expr330 + ((-1 / 2 : Real) * expr3 * Bx_5) + expr303 + expr310)
  let expr336 := ((expr170 * expr265) + (-(((expr172 * expr264) - (expr174 * expr335)))))
  let expr337 := (-(expr336))
  let expr338 := (Bx_0 + expr314 + expr300 + expr330 + (expr3 * expr3 * Bx_4) + expr331 + expr303 + expr315 + expr305)
  let expr339 := ((expr177 * expr270) + (-(((expr179 * expr269) - (expr181 * expr338)))))
  let expr340 := (-(expr339))
  let expr341 := ((expr38 * expr62) - ((expr54 * expr46) - (expr207 * expr306)))
  let expr342 := ((expr82 * expr91) - ((expr88 * expr85) - (expr218 * expr311)))
  let expr343 := ((expr101 * expr110) - ((expr107 * expr104) - (expr229 * expr316)))
  let expr344 := ((expr120 * expr129) - ((expr126 * expr123) - (expr240 * expr321)))
  let expr345 := ((expr137 * expr140) - ((expr139 * expr138) - (expr245 * expr324)))
  let expr346 := ((expr144 * expr147) - ((expr146 * expr145) - (expr250 * expr327)))
  let expr347 := ((expr153 * expr162) - ((expr159 * expr156) - (expr261 * expr332)))
  let expr348 := ((expr170 * expr173) - ((expr172 * expr171) - (expr266 * expr335)))
  let expr349 := ((expr177 * expr180) - ((expr179 * expr178) - (expr271 * expr338)))
  let expr350 := ((expr38 * expr78) + (-(((expr70 * expr46) - (expr207 * expr191)))))
  let expr351 := (chi * expr350)
  let expr352 := ((expr82 * expr97) + (-(((expr94 * expr85) - (expr218 * expr212)))))
  let expr353 := (chi * expr352)
  let expr354 := ((expr101 * expr116) + (-(((expr113 * expr104) - (expr229 * expr223)))))
  let expr355 := (chi * expr354)
  let expr356 := ((expr120 * expr135) + (-(((expr132 * expr123) - (expr240 * expr234)))))
  let expr357 := (chi * expr356)
  let expr358 := ((expr137 * expr142) + (-(((expr141 * expr138) - (expr245 * expr243)))))
  let expr359 := (chi * expr358)
  let expr360 := ((expr144 * expr149) + (-(((expr148 * expr145) - (expr250 * expr248)))))
  let expr361 := (chi * expr360)
  let expr362 := ((expr153 * expr168) + (-(((expr165 * expr156) - (expr261 * expr255)))))
  let expr363 := (chi * expr362)
  let expr364 := ((expr170 * expr175) + (-(((expr174 * expr171) - (expr266 * expr264)))))
  let expr365 := (chi * expr364)
  let expr366 := ((expr177 * expr182) + (-(((expr181 * expr178) - (expr271 * expr269)))))
  let expr367 := (chi * expr366)
  let expr368 := ((expr38 * expr306) - ((expr70 * expr199) - (expr207 * expr62)))
  let expr369 := (expr2 * (gamma * expr368))
  let expr370 := ((expr82 * expr311) - ((expr94 * expr215) - (expr218 * expr91)))
  let expr371 := (expr2 * (gamma * expr370))
  let expr372 := ((expr101 * expr316) - ((expr113 * expr226) - (expr229 * expr110)))
  let expr373 := (expr2 * (gamma * expr372))
  let expr374 := ((expr120 * expr321) - ((expr132 * expr237) - (expr240 * expr129)))
  let expr375 := (expr2 * (gamma * expr374))
  let expr376 := ((expr137 * expr324) - ((expr141 * expr244) - (expr245 * expr140)))
  let expr377 := (expr2 * (gamma * expr376))
  let expr378 := ((expr144 * expr327) - ((expr148 * expr249) - (expr250 * expr147)))
  let expr379 := (expr2 * (gamma * expr378))
  let expr380 := ((expr153 * expr332) - ((expr165 * expr258) - (expr261 * expr162)))
  let expr381 := (expr2 * (gamma * expr380))
  let expr382 := ((expr170 * expr335) - ((expr174 * expr265) - (expr266 * expr173)))
  let expr383 := (expr2 * (gamma * expr382))
  let expr384 := ((expr177 * expr338) - ((expr181 * expr270) - (expr271 * expr180)))
  let expr385 := (expr2 * (gamma * expr384))
  let expr386 := (3 * expr3)
  let expr387 := (-(expr386))
  let expr388 := (expr1 * expr1 * expr387 * expr12)
  let expr389 := (expr1 * expr1 * expr386 * expr29)
  let expr390 := (expr1 * expr1 * expr387 * expr281)
  let expr391 := (expr1 * expr1 * expr386 * expr297)
  let expr392 := (expr1 * expr1 * expr4 * expr12)
  let expr393 := (expr1 * expr1 * expr3 * expr29)
  let expr394 := (expr1 * expr1 * expr4 * expr281)
  let expr395 := (expr1 * expr1 * expr3 * expr297)
  let expr396 := (expr1 * expr1 * (2 / 5 : Real) * expr12)
  let expr397 := (expr1 * expr1 * (2 / 5 : Real) * expr19)
  let expr398 := (expr13 * expr13 * (-1 / 2 : Real) * expr23)
  let expr399 := (expr1 * expr1 * (2 / 5 : Real) * expr27)
  let expr400 := (expr1 * expr1 * (2 / 5 : Real) * expr29)
  let expr401 := (expr1 * expr1 * (2 / 5 : Real) * expr281)
  let expr402 := (expr1 * expr1 * (2 / 5 : Real) * expr287)
  let expr403 := (expr13 * expr13 * (-1 / 2 : Real) * expr291)
  let expr404 := (expr1 * expr1 * (2 / 5 : Real) * expr295)
  let expr405 := (expr1 * expr1 * (2 / 5 : Real) * expr297)
  let expr406 := (-(expr79))
  let expr407 := (-(expr98))
  let expr408 := (-(expr117))
  let expr409 := (-(expr136))
  let expr410 := (-(expr143))
  let expr411 := (-(expr150))
  let expr412 := (-(expr169))
  let expr413 := (-(expr176))
  let expr414 := (-(expr183))
  let expr415 := (expr2 * expr368)
  let expr416 := (expr2 * expr370)
  let expr417 := (expr2 * expr372)
  let expr418 := (expr2 * expr374)
  let expr419 := (expr2 * expr376)
  let expr420 := (expr2 * expr378)
  let expr421 := (expr2 * expr380)
  let expr422 := (expr2 * expr382)
  let expr423 := (expr2 * expr384)
  let expr424 := (-(expr350))
  let expr425 := (-(expr352))
  let expr426 := (-(expr354))
  let expr427 := (-(expr356))
  let expr428 := (-(expr358))
  let expr429 := (-(expr360))
  let expr430 := (-(expr362))
  let expr431 := (-(expr364))
  let expr432 := (-(expr366))
  let expr433 := (chi * expr341)
  let expr434 := (chi * expr342)
  let expr435 := (chi * expr343)
  let expr436 := (chi * expr344)
  let expr437 := (chi * expr345)
  let expr438 := (chi * expr346)
  let expr439 := (chi * expr347)
  let expr440 := (chi * expr348)
  let expr441 := (chi * expr349)
  let expr442 := (expr2 * (gamma * expr208))
  let expr443 := (expr2 * (gamma * expr219))
  let expr444 := (expr2 * (gamma * expr230))
  let expr445 := (expr2 * (gamma * expr241))
  let expr446 := (expr2 * (gamma * expr246))
  let expr447 := (expr2 * (gamma * expr251))
  let expr448 := (expr2 * (gamma * expr262))
  let expr449 := (expr2 * (gamma * expr267))
  let expr450 := (expr2 * (gamma * expr272))
  {
    dg_volume_integral_Dx_0 := 0
    dg_volume_integral_Dx_1 := 0
    dg_volume_integral_Dx_2 := 0
    dg_volume_integral_Dx_3 := ((expr1 * expr1 * expr406) + (expr13 * expr1 * expr407) + (expr1 * expr1 * expr408) +
      (expr1 * expr13 * expr409) + (expr13 * expr13 * expr410) + (expr1 * expr13 * expr411) + (expr1 * expr1 * expr412)
      + (expr13 * expr1 * expr413) + (expr1 * expr1 * expr414))
    dg_volume_integral_Dx_4 := ((expr1 * expr1 * expr4 * expr406) + (expr1 * expr1 * expr3 * expr408) + (expr1 * expr13
      * expr4 * expr409) + (expr1 * expr13 * expr3 * expr411) + (expr1 * expr1 * expr4 * expr412) + (expr1 * expr1 *
      expr3 * expr414))
    dg_volume_integral_Dx_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr406) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr407) + (expr1 * expr1 * (2 / 5 : Real) * expr408) + (expr1 * expr13 * (2 / 5 : Real) * expr409) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr410) + (expr1 * expr13 * (2 / 5 : Real) * expr411) + (expr1 * expr1 * (2 / 5 :
      Real) * expr412) + (expr13 * expr1 * (-1 / 2 : Real) * expr413) + (expr1 * expr1 * (2 / 5 : Real) * expr414))
    dg_volume_integral_Dx_6 := ((expr1 * expr1 * expr387 * expr406) + (expr13 * expr1 * expr387 * expr407) + (expr1 *
      expr1 * expr387 * expr408) + (expr1 * expr1 * expr386 * expr412) + (expr13 * expr1 * expr386 * expr413) + (expr1 *
      expr1 * expr386 * expr414))
    dg_volume_integral_Dx_7 := ((expr1 * expr1 * expr4 * expr387 * expr406) + (expr1 * expr1 * expr3 * expr387 *
      expr408) + (expr1 * expr1 * expr4 * expr386 * expr412) + (expr1 * expr1 * expr3 * expr386 * expr414))
    dg_volume_integral_Dx_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr406) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr407) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr408) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr412) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr413) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr414))
    dg_volume_integral_Dy_0 := 0
    dg_volume_integral_Dy_1 := 0
    dg_volume_integral_Dy_2 := 0
    dg_volume_integral_Dy_3 := expr30
    dg_volume_integral_Dy_4 := (expr392 + (expr1 * expr1 * expr3 * expr19) + (expr1 * expr13 * expr4 * expr22) + (expr1
      * expr13 * expr3 * expr24) + (expr1 * expr1 * expr4 * expr27) + expr393)
    dg_volume_integral_Dy_5 := (expr396 + (expr13 * expr1 * (-1 / 2 : Real) * expr16) + expr397 + (expr1 * expr13 * (2 /
      5 : Real) * expr22) + expr398 + (expr1 * expr13 * (2 / 5 : Real) * expr24) + expr399 + (expr13 * expr1 * (-1 / 2 :
      Real) * expr28) + expr400)
    dg_volume_integral_Dy_6 := (expr388 + (expr13 * expr1 * expr387 * expr16) + (expr1 * expr1 * expr387 * expr19) +
      (expr1 * expr1 * expr386 * expr27) + (expr13 * expr1 * expr386 * expr28) + expr389)
    dg_volume_integral_Dy_7 := ((expr1 * expr1 * expr4 * expr387 * expr12) + (expr1 * expr1 * expr3 * expr387 * expr19)
      + (expr1 * expr1 * expr4 * expr386 * expr27) + (expr1 * expr1 * expr3 * expr386 * expr29))
    dg_volume_integral_Dy_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr12) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr16) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr19) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr27) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr28) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr29))
    dg_volume_integral_Dz_0 := 0
    dg_volume_integral_Dz_1 := 0
    dg_volume_integral_Dz_2 := 0
    dg_volume_integral_Dz_3 := ((expr1 * expr1 * expr415) + (expr13 * expr1 * expr416) + (expr1 * expr1 * expr417) +
      (expr1 * expr13 * expr418) + (expr13 * expr13 * expr419) + (expr1 * expr13 * expr420) + (expr1 * expr1 * expr421)
      + (expr13 * expr1 * expr422) + (expr1 * expr1 * expr423))
    dg_volume_integral_Dz_4 := ((expr1 * expr1 * expr4 * expr415) + (expr1 * expr1 * expr3 * expr417) + (expr1 * expr13
      * expr4 * expr418) + (expr1 * expr13 * expr3 * expr420) + (expr1 * expr1 * expr4 * expr421) + (expr1 * expr1 *
      expr3 * expr423))
    dg_volume_integral_Dz_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr415) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr416) + (expr1 * expr1 * (2 / 5 : Real) * expr417) + (expr1 * expr13 * (2 / 5 : Real) * expr418) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr419) + (expr1 * expr13 * (2 / 5 : Real) * expr420) + (expr1 * expr1 * (2 / 5 :
      Real) * expr421) + (expr13 * expr1 * (-1 / 2 : Real) * expr422) + (expr1 * expr1 * (2 / 5 : Real) * expr423))
    dg_volume_integral_Dz_6 := ((expr1 * expr1 * expr387 * expr415) + (expr13 * expr1 * expr387 * expr416) + (expr1 *
      expr1 * expr387 * expr417) + (expr1 * expr1 * expr386 * expr421) + (expr13 * expr1 * expr386 * expr422) + (expr1 *
      expr1 * expr386 * expr423))
    dg_volume_integral_Dz_7 := ((expr1 * expr1 * expr4 * expr387 * expr415) + (expr1 * expr1 * expr3 * expr387 *
      expr417) + (expr1 * expr1 * expr4 * expr386 * expr421) + (expr1 * expr1 * expr3 * expr386 * expr423))
    dg_volume_integral_Dz_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr415) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr416) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr417) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr421) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr422) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr423))
    dg_volume_integral_Bx_0 := 0
    dg_volume_integral_Bx_1 := 0
    dg_volume_integral_Bx_2 := 0
    dg_volume_integral_Bx_3 := ((expr1 * expr1 * expr307) + (expr13 * expr1 * expr312) + (expr1 * expr1 * expr317) +
      (expr1 * expr13 * expr322) + (expr13 * expr13 * expr325) + (expr1 * expr13 * expr328) + (expr1 * expr1 * expr333)
      + (expr13 * expr1 * expr336) + (expr1 * expr1 * expr339))
    dg_volume_integral_Bx_4 := ((expr1 * expr1 * expr4 * expr307) + (expr1 * expr1 * expr3 * expr317) + (expr1 * expr13
      * expr4 * expr322) + (expr1 * expr13 * expr3 * expr328) + (expr1 * expr1 * expr4 * expr333) + (expr1 * expr1 *
      expr3 * expr339))
    dg_volume_integral_Bx_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr307) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr312) + (expr1 * expr1 * (2 / 5 : Real) * expr317) + (expr1 * expr13 * (2 / 5 : Real) * expr322) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr325) + (expr1 * expr13 * (2 / 5 : Real) * expr328) + (expr1 * expr1 * (2 / 5 :
      Real) * expr333) + (expr13 * expr1 * (-1 / 2 : Real) * expr336) + (expr1 * expr1 * (2 / 5 : Real) * expr339))
    dg_volume_integral_Bx_6 := ((expr1 * expr1 * expr387 * expr307) + (expr13 * expr1 * expr387 * expr312) + (expr1 *
      expr1 * expr387 * expr317) + (expr1 * expr1 * expr386 * expr333) + (expr13 * expr1 * expr386 * expr336) + (expr1 *
      expr1 * expr386 * expr339))
    dg_volume_integral_Bx_7 := ((expr1 * expr1 * expr4 * expr387 * expr307) + (expr1 * expr1 * expr3 * expr387 *
      expr317) + (expr1 * expr1 * expr4 * expr386 * expr333) + (expr1 * expr1 * expr3 * expr386 * expr339))
    dg_volume_integral_Bx_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr307) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr312) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr317) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr333) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr336) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr339))
    dg_volume_integral_By_0 := 0
    dg_volume_integral_By_1 := 0
    dg_volume_integral_By_2 := 0
    dg_volume_integral_By_3 := expr298
    dg_volume_integral_By_4 := (expr394 + (expr1 * expr1 * expr3 * expr287) + (expr1 * expr13 * expr4 * expr290) +
      (expr1 * expr13 * expr3 * expr292) + (expr1 * expr1 * expr4 * expr295) + expr395)
    dg_volume_integral_By_5 := (expr401 + (expr13 * expr1 * (-1 / 2 : Real) * expr284) + expr402 + (expr1 * expr13 * (2
      / 5 : Real) * expr290) + expr403 + (expr1 * expr13 * (2 / 5 : Real) * expr292) + expr404 + (expr13 * expr1 * (-1 /
      2 : Real) * expr296) + expr405)
    dg_volume_integral_By_6 := (expr390 + (expr13 * expr1 * expr387 * expr284) + (expr1 * expr1 * expr387 * expr287) +
      (expr1 * expr1 * expr386 * expr295) + (expr13 * expr1 * expr386 * expr296) + expr391)
    dg_volume_integral_By_7 := ((expr1 * expr1 * expr4 * expr387 * expr281) + (expr1 * expr1 * expr3 * expr387 *
      expr287) + (expr1 * expr1 * expr4 * expr386 * expr295) + (expr1 * expr1 * expr3 * expr386 * expr297))
    dg_volume_integral_By_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr281) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr284) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr287) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr295) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr296) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr297))
    dg_volume_integral_Bz_0 := 0
    dg_volume_integral_Bz_1 := 0
    dg_volume_integral_Bz_2 := 0
    dg_volume_integral_Bz_3 := ((expr1 * expr1 * expr424) + (expr13 * expr1 * expr425) + (expr1 * expr1 * expr426) +
      (expr1 * expr13 * expr427) + (expr13 * expr13 * expr428) + (expr1 * expr13 * expr429) + (expr1 * expr1 * expr430)
      + (expr13 * expr1 * expr431) + (expr1 * expr1 * expr432))
    dg_volume_integral_Bz_4 := ((expr1 * expr1 * expr4 * expr424) + (expr1 * expr1 * expr3 * expr426) + (expr1 * expr13
      * expr4 * expr427) + (expr1 * expr13 * expr3 * expr429) + (expr1 * expr1 * expr4 * expr430) + (expr1 * expr1 *
      expr3 * expr432))
    dg_volume_integral_Bz_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr424) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr425) + (expr1 * expr1 * (2 / 5 : Real) * expr426) + (expr1 * expr13 * (2 / 5 : Real) * expr427) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr428) + (expr1 * expr13 * (2 / 5 : Real) * expr429) + (expr1 * expr1 * (2 / 5 :
      Real) * expr430) + (expr13 * expr1 * (-1 / 2 : Real) * expr431) + (expr1 * expr1 * (2 / 5 : Real) * expr432))
    dg_volume_integral_Bz_6 := ((expr1 * expr1 * expr387 * expr424) + (expr13 * expr1 * expr387 * expr425) + (expr1 *
      expr1 * expr387 * expr426) + (expr1 * expr1 * expr386 * expr430) + (expr13 * expr1 * expr386 * expr431) + (expr1 *
      expr1 * expr386 * expr432))
    dg_volume_integral_Bz_7 := ((expr1 * expr1 * expr4 * expr387 * expr424) + (expr1 * expr1 * expr3 * expr387 *
      expr426) + (expr1 * expr1 * expr4 * expr386 * expr430) + (expr1 * expr1 * expr3 * expr386 * expr432))
    dg_volume_integral_Bz_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr424) + (expr13 * expr1 * (-1 / 2 : Real)
      * expr387 * expr425) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr426) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr430) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr431) + (expr1 * expr1 * (2 / 5 : Real) *
      expr386 * expr432))
    dg_volume_integral_phi_0 := 0
    dg_volume_integral_phi_1 := 0
    dg_volume_integral_phi_2 := 0
    dg_volume_integral_phi_3 := ((expr1 * expr1 * expr433) + (expr13 * expr1 * expr434) + (expr1 * expr1 * expr435) +
      (expr1 * expr13 * expr436) + (expr13 * expr13 * expr437) + (expr1 * expr13 * expr438) + (expr1 * expr1 * expr439)
      + (expr13 * expr1 * expr440) + (expr1 * expr1 * expr441))
    dg_volume_integral_phi_4 := ((expr1 * expr1 * expr4 * expr433) + (expr1 * expr1 * expr3 * expr435) + (expr1 * expr13
      * expr4 * expr436) + (expr1 * expr13 * expr3 * expr438) + (expr1 * expr1 * expr4 * expr439) + (expr1 * expr1 *
      expr3 * expr441))
    dg_volume_integral_phi_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr433) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr434) + (expr1 * expr1 * (2 / 5 : Real) * expr435) + (expr1 * expr13 * (2 / 5 : Real) * expr436) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr437) + (expr1 * expr13 * (2 / 5 : Real) * expr438) + (expr1 * expr1 * (2 / 5 :
      Real) * expr439) + (expr13 * expr1 * (-1 / 2 : Real) * expr440) + (expr1 * expr1 * (2 / 5 : Real) * expr441))
    dg_volume_integral_phi_6 := ((expr1 * expr1 * expr387 * expr433) + (expr13 * expr1 * expr387 * expr434) + (expr1 *
      expr1 * expr387 * expr435) + (expr1 * expr1 * expr386 * expr439) + (expr13 * expr1 * expr386 * expr440) + (expr1 *
      expr1 * expr386 * expr441))
    dg_volume_integral_phi_7 := ((expr1 * expr1 * expr4 * expr387 * expr433) + (expr1 * expr1 * expr3 * expr387 *
      expr435) + (expr1 * expr1 * expr4 * expr386 * expr439) + (expr1 * expr1 * expr3 * expr386 * expr441))
    dg_volume_integral_phi_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr433) + (expr13 * expr1 * (-1 / 2 :
      Real) * expr387 * expr434) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr435) + (expr1 * expr1 * (2 / 5 :
      Real) * expr386 * expr439) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr440) + (expr1 * expr1 * (2 / 5 :
      Real) * expr386 * expr441))
    dg_volume_integral_psi_0 := 0
    dg_volume_integral_psi_1 := 0
    dg_volume_integral_psi_2 := 0
    dg_volume_integral_psi_3 := ((expr1 * expr1 * expr442) + (expr13 * expr1 * expr443) + (expr1 * expr1 * expr444) +
      (expr1 * expr13 * expr445) + (expr13 * expr13 * expr446) + (expr1 * expr13 * expr447) + (expr1 * expr1 * expr448)
      + (expr13 * expr1 * expr449) + (expr1 * expr1 * expr450))
    dg_volume_integral_psi_4 := ((expr1 * expr1 * expr4 * expr442) + (expr1 * expr1 * expr3 * expr444) + (expr1 * expr13
      * expr4 * expr445) + (expr1 * expr13 * expr3 * expr447) + (expr1 * expr1 * expr4 * expr448) + (expr1 * expr1 *
      expr3 * expr450))
    dg_volume_integral_psi_5 := ((expr1 * expr1 * (2 / 5 : Real) * expr442) + (expr13 * expr1 * (-1 / 2 : Real) *
      expr443) + (expr1 * expr1 * (2 / 5 : Real) * expr444) + (expr1 * expr13 * (2 / 5 : Real) * expr445) + (expr13 *
      expr13 * (-1 / 2 : Real) * expr446) + (expr1 * expr13 * (2 / 5 : Real) * expr447) + (expr1 * expr1 * (2 / 5 :
      Real) * expr448) + (expr13 * expr1 * (-1 / 2 : Real) * expr449) + (expr1 * expr1 * (2 / 5 : Real) * expr450))
    dg_volume_integral_psi_6 := ((expr1 * expr1 * expr387 * expr442) + (expr13 * expr1 * expr387 * expr443) + (expr1 *
      expr1 * expr387 * expr444) + (expr1 * expr1 * expr386 * expr448) + (expr13 * expr1 * expr386 * expr449) + (expr1 *
      expr1 * expr386 * expr450))
    dg_volume_integral_psi_7 := ((expr1 * expr1 * expr4 * expr387 * expr442) + (expr1 * expr1 * expr3 * expr387 *
      expr444) + (expr1 * expr1 * expr4 * expr386 * expr448) + (expr1 * expr1 * expr3 * expr386 * expr450))
    dg_volume_integral_psi_8 := ((expr1 * expr1 * (2 / 5 : Real) * expr387 * expr442) + (expr13 * expr1 * (-1 / 2 :
      Real) * expr387 * expr443) + (expr1 * expr1 * (2 / 5 : Real) * expr387 * expr444) + (expr1 * expr1 * (2 / 5 :
      Real) * expr386 * expr448) + (expr13 * expr1 * (-1 / 2 : Real) * expr386 * expr449) + (expr1 * expr1 * (2 / 5 :
      Real) * expr386 * expr450))
    dg_volume_integral_alpha_0 := 0
    dg_volume_integral_alpha_1 := 0
    dg_volume_integral_alpha_2 := 0
    dg_volume_integral_alpha_3 := 0
    dg_volume_integral_alpha_4 := 0
    dg_volume_integral_alpha_5 := 0
    dg_volume_integral_alpha_6 := 0
    dg_volume_integral_alpha_7 := 0
    dg_volume_integral_alpha_8 := 0
    dg_volume_integral_beta_x_0 := 0
    dg_volume_integral_beta_x_1 := 0
    dg_volume_integral_beta_x_2 := 0
    dg_volume_integral_beta_x_3 := 0
    dg_volume_integral_beta_x_4 := 0
    dg_volume_integral_beta_x_5 := 0
    dg_volume_integral_beta_x_6 := 0
    dg_volume_integral_beta_x_7 := 0
    dg_volume_integral_beta_x_8 := 0
    dg_volume_integral_beta_y_0 := 0
    dg_volume_integral_beta_y_1 := 0
    dg_volume_integral_beta_y_2 := 0
    dg_volume_integral_beta_y_3 := 0
    dg_volume_integral_beta_y_4 := 0
    dg_volume_integral_beta_y_5 := 0
    dg_volume_integral_beta_y_6 := 0
    dg_volume_integral_beta_y_7 := 0
    dg_volume_integral_beta_y_8 := 0
    dg_volume_integral_beta_z_0 := 0
    dg_volume_integral_beta_z_1 := 0
    dg_volume_integral_beta_z_2 := 0
    dg_volume_integral_beta_z_3 := 0
    dg_volume_integral_beta_z_4 := 0
    dg_volume_integral_beta_z_5 := 0
    dg_volume_integral_beta_z_6 := 0
    dg_volume_integral_beta_z_7 := 0
    dg_volume_integral_beta_z_8 := 0
  }

def PublishedXClaim : Prop :=
  ∀ (C : Coordinates) (U : State)
    (P : Parameters),
    let U_DG : ModalState :=
      {
        dg_state_Dx_0 := U.Dx
        dg_state_Dx_1 := 0
        dg_state_Dx_2 := 0
        dg_state_Dx_3 := 0
        dg_state_Dx_4 := 0
        dg_state_Dx_5 := 0
        dg_state_Dx_6 := 0
        dg_state_Dx_7 := 0
        dg_state_Dx_8 := 0
        dg_state_Dy_0 := U.Dy
        dg_state_Dy_1 := 0
        dg_state_Dy_2 := 0
        dg_state_Dy_3 := 0
        dg_state_Dy_4 := 0
        dg_state_Dy_5 := 0
        dg_state_Dy_6 := 0
        dg_state_Dy_7 := 0
        dg_state_Dy_8 := 0
        dg_state_Dz_0 := U.Dz
        dg_state_Dz_1 := 0
        dg_state_Dz_2 := 0
        dg_state_Dz_3 := 0
        dg_state_Dz_4 := 0
        dg_state_Dz_5 := 0
        dg_state_Dz_6 := 0
        dg_state_Dz_7 := 0
        dg_state_Dz_8 := 0
        dg_state_Bx_0 := U.Bx
        dg_state_Bx_1 := 0
        dg_state_Bx_2 := 0
        dg_state_Bx_3 := 0
        dg_state_Bx_4 := 0
        dg_state_Bx_5 := 0
        dg_state_Bx_6 := 0
        dg_state_Bx_7 := 0
        dg_state_Bx_8 := 0
        dg_state_By_0 := U.By
        dg_state_By_1 := 0
        dg_state_By_2 := 0
        dg_state_By_3 := 0
        dg_state_By_4 := 0
        dg_state_By_5 := 0
        dg_state_By_6 := 0
        dg_state_By_7 := 0
        dg_state_By_8 := 0
        dg_state_Bz_0 := U.Bz
        dg_state_Bz_1 := 0
        dg_state_Bz_2 := 0
        dg_state_Bz_3 := 0
        dg_state_Bz_4 := 0
        dg_state_Bz_5 := 0
        dg_state_Bz_6 := 0
        dg_state_Bz_7 := 0
        dg_state_Bz_8 := 0
        dg_state_phi_0 := U.phi
        dg_state_phi_1 := 0
        dg_state_phi_2 := 0
        dg_state_phi_3 := 0
        dg_state_phi_4 := 0
        dg_state_phi_5 := 0
        dg_state_phi_6 := 0
        dg_state_phi_7 := 0
        dg_state_phi_8 := 0
        dg_state_psi_0 := U.psi
        dg_state_psi_1 := 0
        dg_state_psi_2 := 0
        dg_state_psi_3 := 0
        dg_state_psi_4 := 0
        dg_state_psi_5 := 0
        dg_state_psi_6 := 0
        dg_state_psi_7 := 0
        dg_state_psi_8 := 0
        dg_state_alpha_0 := U.alpha
        dg_state_alpha_1 := 0
        dg_state_alpha_2 := 0
        dg_state_alpha_3 := 0
        dg_state_alpha_4 := 0
        dg_state_alpha_5 := 0
        dg_state_alpha_6 := 0
        dg_state_alpha_7 := 0
        dg_state_alpha_8 := 0
        dg_state_beta_x_0 := U.beta_x
        dg_state_beta_x_1 := 0
        dg_state_beta_x_2 := 0
        dg_state_beta_x_3 := 0
        dg_state_beta_x_4 := 0
        dg_state_beta_x_5 := 0
        dg_state_beta_x_6 := 0
        dg_state_beta_x_7 := 0
        dg_state_beta_x_8 := 0
        dg_state_beta_y_0 := U.beta_y
        dg_state_beta_y_1 := 0
        dg_state_beta_y_2 := 0
        dg_state_beta_y_3 := 0
        dg_state_beta_y_4 := 0
        dg_state_beta_y_5 := 0
        dg_state_beta_y_6 := 0
        dg_state_beta_y_7 := 0
        dg_state_beta_y_8 := 0
        dg_state_beta_z_0 := U.beta_z
        dg_state_beta_z_1 := 0
        dg_state_beta_z_2 := 0
        dg_state_beta_z_3 := 0
        dg_state_beta_z_4 := 0
        dg_state_beta_z_5 := 0
        dg_state_beta_z_6 := 0
        dg_state_beta_z_7 := 0
        dg_state_beta_z_8 := 0
      }
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Dx_1) = 4 * (xFluxExprs C P U).flux_Dx ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Dy_1) = 4 * (xFluxExprs C P U).flux_Dy ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Dz_1) = 4 * (xFluxExprs C P U).flux_Dz ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Bx_1) = 4 * (xFluxExprs C P U).flux_Bx ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_By_1) = 4 * (xFluxExprs C P U).flux_By ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Bz_1) = 4 * (xFluxExprs C P U).flux_Bz ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_phi_1) = 4 * (xFluxExprs C P U).flux_phi ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_psi_1) = 4 * (xFluxExprs C P U).flux_psi ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_alpha_1) = 4 * (xFluxExprs C P U).flux_alpha ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_x_1) = 4 * (xFluxExprs C P U).flux_beta_x ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_y_1) = 4 * (xFluxExprs C P U).flux_beta_y ∧
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_z_1) = 4 * (xFluxExprs C P U).flux_beta_z

def PublishedYClaim : Prop :=
  ∀ (C : Coordinates) (U : State)
    (P : Parameters),
    let U_DG : ModalState :=
      {
        dg_state_Dx_0 := U.Dx
        dg_state_Dx_1 := 0
        dg_state_Dx_2 := 0
        dg_state_Dx_3 := 0
        dg_state_Dx_4 := 0
        dg_state_Dx_5 := 0
        dg_state_Dx_6 := 0
        dg_state_Dx_7 := 0
        dg_state_Dx_8 := 0
        dg_state_Dy_0 := U.Dy
        dg_state_Dy_1 := 0
        dg_state_Dy_2 := 0
        dg_state_Dy_3 := 0
        dg_state_Dy_4 := 0
        dg_state_Dy_5 := 0
        dg_state_Dy_6 := 0
        dg_state_Dy_7 := 0
        dg_state_Dy_8 := 0
        dg_state_Dz_0 := U.Dz
        dg_state_Dz_1 := 0
        dg_state_Dz_2 := 0
        dg_state_Dz_3 := 0
        dg_state_Dz_4 := 0
        dg_state_Dz_5 := 0
        dg_state_Dz_6 := 0
        dg_state_Dz_7 := 0
        dg_state_Dz_8 := 0
        dg_state_Bx_0 := U.Bx
        dg_state_Bx_1 := 0
        dg_state_Bx_2 := 0
        dg_state_Bx_3 := 0
        dg_state_Bx_4 := 0
        dg_state_Bx_5 := 0
        dg_state_Bx_6 := 0
        dg_state_Bx_7 := 0
        dg_state_Bx_8 := 0
        dg_state_By_0 := U.By
        dg_state_By_1 := 0
        dg_state_By_2 := 0
        dg_state_By_3 := 0
        dg_state_By_4 := 0
        dg_state_By_5 := 0
        dg_state_By_6 := 0
        dg_state_By_7 := 0
        dg_state_By_8 := 0
        dg_state_Bz_0 := U.Bz
        dg_state_Bz_1 := 0
        dg_state_Bz_2 := 0
        dg_state_Bz_3 := 0
        dg_state_Bz_4 := 0
        dg_state_Bz_5 := 0
        dg_state_Bz_6 := 0
        dg_state_Bz_7 := 0
        dg_state_Bz_8 := 0
        dg_state_phi_0 := U.phi
        dg_state_phi_1 := 0
        dg_state_phi_2 := 0
        dg_state_phi_3 := 0
        dg_state_phi_4 := 0
        dg_state_phi_5 := 0
        dg_state_phi_6 := 0
        dg_state_phi_7 := 0
        dg_state_phi_8 := 0
        dg_state_psi_0 := U.psi
        dg_state_psi_1 := 0
        dg_state_psi_2 := 0
        dg_state_psi_3 := 0
        dg_state_psi_4 := 0
        dg_state_psi_5 := 0
        dg_state_psi_6 := 0
        dg_state_psi_7 := 0
        dg_state_psi_8 := 0
        dg_state_alpha_0 := U.alpha
        dg_state_alpha_1 := 0
        dg_state_alpha_2 := 0
        dg_state_alpha_3 := 0
        dg_state_alpha_4 := 0
        dg_state_alpha_5 := 0
        dg_state_alpha_6 := 0
        dg_state_alpha_7 := 0
        dg_state_alpha_8 := 0
        dg_state_beta_x_0 := U.beta_x
        dg_state_beta_x_1 := 0
        dg_state_beta_x_2 := 0
        dg_state_beta_x_3 := 0
        dg_state_beta_x_4 := 0
        dg_state_beta_x_5 := 0
        dg_state_beta_x_6 := 0
        dg_state_beta_x_7 := 0
        dg_state_beta_x_8 := 0
        dg_state_beta_y_0 := U.beta_y
        dg_state_beta_y_1 := 0
        dg_state_beta_y_2 := 0
        dg_state_beta_y_3 := 0
        dg_state_beta_y_4 := 0
        dg_state_beta_y_5 := 0
        dg_state_beta_y_6 := 0
        dg_state_beta_y_7 := 0
        dg_state_beta_y_8 := 0
        dg_state_beta_z_0 := U.beta_z
        dg_state_beta_z_1 := 0
        dg_state_beta_z_2 := 0
        dg_state_beta_z_3 := 0
        dg_state_beta_z_4 := 0
        dg_state_beta_z_5 := 0
        dg_state_beta_z_6 := 0
        dg_state_beta_z_7 := 0
        dg_state_beta_z_8 := 0
      }
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Dx_3) = 4 * (yFluxExprs C P U).flux_Dx ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Dy_3) = 4 * (yFluxExprs C P U).flux_Dy ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Dz_3) = 4 * (yFluxExprs C P U).flux_Dz ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Bx_3) = 4 * (yFluxExprs C P U).flux_Bx ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_By_3) = 4 * (yFluxExprs C P U).flux_By ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Bz_3) = 4 * (yFluxExprs C P U).flux_Bz ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_phi_3) = 4 * (yFluxExprs C P U).flux_phi ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_psi_3) = 4 * (yFluxExprs C P U).flux_psi ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_alpha_3) = 4 * (yFluxExprs C P U).flux_alpha ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_x_3) = 4 * (yFluxExprs C P U).flux_beta_x ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_y_3) = 4 * (yFluxExprs C P U).flux_beta_y ∧
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_z_3) = 4 * (yFluxExprs C P U).flux_beta_z

end gr_hyperbolic_maxwell_2d_p2_modal_dg
