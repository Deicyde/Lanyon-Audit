# A counterexample to Lanyon’s GR Maxwell theorem

Lanyon AI Inc. published the following theorem in [`lanyonai/GeneralRelativisticMaxwell`, commit `10b2644`, lines 7374–7498](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7498) of `proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean`.

```text
gr_hyperbolic_maxwell_2d_p2_modal_dg.xVolumeIntegralLinearityPreservation
```

**[Challenge.lean](Challenge.lean) proves the negation of the full statement.** Lanyon claims that for every choice of coordinates, state and parameters, a constant modal state satisfies twelve equalities. For the input below, the [third equality, line 7489](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7489), reduces to **2 = −2**.

```lean
((xVolumeIntegralExprs C P U_DG).dg_volume_integral_Dz_1) = 4 * (xFluxExprs C P U).flux_Dz
```

<details>
<summary>Read the exact theorem statement as published, through the opening of the proof</summary>

```lean
theorem xVolumeIntegralLinearityPreservation (C : Coordinates) (U : State)
    (P : Parameters) :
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
    ((xVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_z_1) = 4 * (xFluxExprs C P U).flux_beta_z := by
```

</details>

## Why the equality fails

| Input | Value |
|---|---|
| Coordinates | $(0,0)$ |
| State | $D_z = 1$, $\alpha = 1$, $\beta_x = 1/2$. All other fields are zero. |
| Parameters | $c = 1$, $\chi = \gamma = 1/2$ |
| Modal coefficients | The theorem puts the state in mode zero and sets every higher mode to zero. |

The [flux formula](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L80-L92) and the [volume integrand](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L5822-L5823) give opposite signs to the $\beta_x D_z$ term. With this input, it is the only nonzero contribution.

| Side of the third equality | Calculation | Result |
|---|---|---|
| Left, [volume term](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L6115-L6117) | The integrand is $+1/2$ throughout the reference square of area 4. | **+2** |
| Right, four times the flux | $4 \times (-1/2)$ | **−2** |

One failed equality refutes the conjunction. The calculation is exact over the reals. The [C test](maxwell_test.c) also reproduces both values using Lanyon’s routines and passes the upstream state and parameter checks.

## What Lean checks

Lanyon’s [published proof script](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7498-L7521) left three goals open for this theorem when run with Lean 4.37.0-rc2. A failed script alone would leave the truth of the statement undecided.

[**LanyonStatement.lean**](LanyonStatement.lean#L1126-L1251) turns the three theorem arguments into universal quantifiers and names the resulting proposition `PublishedClaim`. It keeps the original definitions, the construction of `U_DG` and all twelve equalities. It omits Lanyon’s proof.

[**Challenge.lean**](Challenge.lean) proves `theorem counterexample : ¬ PublishedClaim`. It assumes the statement for contradiction, supplies the input above and selects the third equality with `(h C U P).2.2.1`. Lean’s `norm_num` tactic evaluates the two expressions and closes the contradiction. This result concerns the cited theorem at the pinned revision.

## Reproduce the challenge

From the repository root, with [Elan](https://github.com/leanprover/elan) and Python 3.9+ installed, run

```sh
python3 check_source.py
MATHLIB_NO_CACHE_ON_UPDATE=1 lake update
lake exe cache get $(awk '/^import Mathlib/ {print $2}' LanyonStatement.lean)
lake build Challenge
```

[The source check](check_source.py) verifies the Git blob IDs of both [upstream snapshots](upstream), checks both quotations above and reconstructs the entire statement file for comparison. It runs offline. The Lake project pins [Lean 4.37.0-rc2](lean-toolchain) and [Mathlib `f5b7d33`](lakefile.toml). The cache command downloads the dependencies of the seven imports.

A successful build proves the negation. The final `#print axioms counterexample` should list only `propext`, `Classical.choice` and `Quot.sound`. [GitHub Actions](https://github.com/Deicyde/lanyon-maxwell-counterexample/actions/workflows/challenge.yml) runs these checks and the C test.

### Reproduce the numbers with a C11 compiler

```sh
cc -std=c11 -O2 maxwell_test.c -lm -o maxwell-test
./maxwell-test
```

```text
x flux for Dz = -0.5
volume term = 2
4 times the flux = -2
```

The test exits with status zero when it reproduces these values.

The upstream source and extracted definitions are copyright 2026 Lanyon AI Inc. and distributed under the [MIT license](LICENSE). This is an independent reproduction.
