# Lanyon audit

**Lean rejected two proofs in Lanyon’s December 19, 2026 GR Maxwell release.** In the [replay of Lanyon’s original files](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060611), each script leaves three equalities unproved. [Challenge.lean](Challenge.lean#L38-L72) proves both statements false, and Lanyon’s C code reproduces all six discrepancies. The public record does not tell us which checks Lanyon ran before publication.

The [December 19 commit](https://github.com/lanyonai/GeneralRelativisticMaxwell/commit/10b264433d1c34bd6947af270109a79491fb772c), one day before [Lanyon’s announcement](https://x.com/lanyon_ai/status/2134688569302081550), added the affected 2D degree-two solver and the Runge–Kutta formulas discussed below. The flux and speed discrepancy predates the release. [jasisz reported it on August 18](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1), four months before the same formulas shipped again.

[Two rejected proofs](#two-published-claims-that-lean-rejects) · [Two GR specification findings](#two-gr-maxwell-specification-findings) · [Other six repositories](audit/specs/) · [Reproduce the GR checks](#reproduce-the-challenge)

## Two published claims that Lean rejects

Both theorems concern the 2D degree-two discontinuous Galerkin solver. Each claims that, for every constant state, twelve volume terms equal four times the corresponding flux. One failed equality refutes the whole statement. **Three fail in each direction.**

| Lanyon’s theorem | One counterexample | Lean proof |
|---|---|---|
| [`xVolumeIntegralLinearityPreservation`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7498) | With $D_z=1$ and $\beta_x=1/2$, the [third equality](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7489) requires **+2 = −2**. | [`¬ PublishedXClaim`](Challenge.lean#L38-L54) |
| [`yVolumeIntegralLinearityPreservation`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7523-L7647) | With $B_y=1$ and $\beta_x=1/2$, the [fourth equality](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7639) requires **−2 = +2**. | [`¬ PublishedYClaim`](Challenge.lean#L56-L72) |

Both examples use the origin, $c=\alpha=1$ and $\chi=\gamma=1/2$. All unlisted state fields are zero. The [C test](maxwell_test.c) checks that Lanyon’s validators accept the inputs.

## Two GR Maxwell specification findings

### 1. The 1D flux and speed table disagree

Lanyon’s [Racket specification](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L43) defines both the flux and the wave speeds. Set $\alpha=1/4$, $c=\chi=\gamma=1$ and all other state fields to zero. Varying just $(D_x,\phi)$ gives the flux $(\phi,D_x/4)$. Its Jacobian sends $(2,1)$ to $(1,1/2)$, exactly half the original vector. The other ten components stay zero.

The **published flux has a characteristic speed of 1/2**. The largest magnitude in the published table is **1/4**. The [HLL speed estimates](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L124-L129) also give only $[-1/4,1/4]$.

The [July](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/b13da44d9e93e9f3c8dbdab48590fc2e08a8bff3/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L43) and [December](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L43) flux and speed definitions are identical. As [jasisz explained](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1#issuecomment-5327779112), the flux includes the lapse $\alpha$ in only one of the two coupled terms. This audit establishes the inconsistency. Deciding which formula to change requires the intended physical model.

**Why the proofs pass.** [`xHyperbolicity`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L462-L474) asks for a real number equal to each already real-valued entry. [`xWaveStability`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L499-L511) compares two lists computed from the same formulas. Neither checks that the listed values are eigenvalues of the flux Jacobian. In July 2026, demirelo documented the hyperbolicity template in [AdvectionDiffusion #2](https://github.com/lanyonai/AdvectionDiffusion/issues/2) and [MaxwellEquations #1](https://github.com/lanyonai/MaxwellEquations/issues/1).

[Lean proof for all 12 rows](audit/spectrum/Spectrum.lean#L36-L69) · [C test](audit/spectrum/spectrum_test.c) · [Full calculation](audit/spectrum/)

### 2. The second Runge–Kutta stage updates Dy with the Dz derivative

The [2D](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_2d.rkt#L312-L314) and [3D](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L438-L440) Racket specifications use `Dz1_rhs` in the `Dy` update. The same error occurs in seven functions. [SSP-RK3](https://gkeyll.readthedocs.io/en/latest/dev/ssp-rk.html#ssp-rk3) applies the update to each component with its own derivative.

```text
Published Dy₂     3/4 Dy₀ + 1/4 (Dy₁ + dt · Dz1_rhs)
SSP-RK3 Dy₂       3/4 Dy₀ + 1/4 (Dy₁ + dt · Dy1_rhs)
```

Set `dt = 1`, `Dy₀ = Dy₁ = Dy1_rhs = 0` and `Dz1_rhs = 1`. All seven functions return **Dy₂ = 1/4**. The componentwise formula gives **Dy₂ = 0**.

**Why the proofs pass.** The [consistency checks](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d.lean#L3941-L3946) set the time step to zero. The [equilibrium checks](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d.lean#L4214-L4232) set every derivative to zero. Both choices erase the disputed term, so all 14 checks pass.

[Lean proof for each function](audit/stages/check_stages.py#L31-L46) · [C test](audit/stages/stage_test.c) · [All seven cases](audit/stages/)

These examples concern local formulas and a stage update with supplied derivatives. They do not establish instability of an entire simulation.

## The other six repositories

The [specification audit](audit/specs/) covers all **92 Racket files** in the six other solver repositories at the [December revisions](audit/revisions.json). It distinguishes disagreements between formulas, missing input conditions and C behavior. Several reproduce earlier reports, credited alongside each result.

| Solver | Example from the December code |
|---|---|
| [Electrostatic Vlasov](audit/specs/vlasov/) | A mixed volume term is **0** where direct integration gives **4/3**. |
| [Compressible Euler and ideal MHD](audit/specs/fluids/) | Three cells with positive pressure reconstruct a face with pressure **−1/2**. |
| [Maxwell](audit/specs/maxwell/) | The flux and table give a speed of **4**. The HLL interval is **[−2, 2]**. |
| [Advection–diffusion and Burgers](audit/specs/scalars/) | Positive diagonal entries allow a diffusion tensor with **a negative direction**. |

[All counterexamples and controls](audit/specs/) · [Replay of 106 Lean files](audit/) · [Our classification of the 3,634 passing claims](audit/substance/)

## Exact theorems published by Lanyon

Both declarations appear in [`proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7670) in the namespace `gr_hyperbolic_maxwell_2d_p2_modal_dg`. The excerpts include every hypothesis and equality, through the opening `:= by`. [The source check](check_source.py) compares each quotation with the pinned file byte for byte after normalizing line endings.

<details>
<summary>Read the exact x-direction declaration, through the opening of its proof</summary>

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

<details>
<summary>Read the exact y-direction declaration, through the opening of its proof</summary>

```lean
theorem yVolumeIntegralLinearityPreservation (C : Coordinates) (U : State)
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
    ((yVolumeIntegralExprs C P U_DG).dg_volume_integral_beta_z_3) = 4 * (yFluxExprs C P U).flux_beta_z := by
```

</details>

## Six failed equalities

Both theorems put the state in mode zero, set all higher modes to zero and equate a volume term to four times a flux. Each row below gives a separate contradiction over the reals. The line links point to the original equalities.

Use coordinates $(0,0)$, parameters $c=1$, $\chi=\gamma=1/2$ and $\alpha=1$. Set the two additional fields shown in the table and leave all other state fields zero.

| Original equality | Additional nonzero fields | Volume term | Four times the flux | Lean proof |
|---|---|---:|---:|---|
| [x, 3rd, Dz](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7489) | $D_z=1$, $\beta_x=1/2$ | +2 | −2 | [L39](Challenge.lean#L39-L42) |
| [x, 5th, By](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7491) | $B_y=1$, $\beta_x=1/2$ | +2 | −2 | [L45](Challenge.lean#L45-L48) |
| [x, 7th, phi](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7493) | $B_z=1$, $\beta_y=1/2$ | −1 | +1 | [L51](Challenge.lean#L51-L54) |
| [y, 4th, Bx](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7639) | $B_y=1$, $\beta_x=1/2$ | −2 | +2 | [L57](Challenge.lean#L57-L60) |
| [y, 6th, Bz](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7641) | $B_z=1$, $\beta_y=1/2$ | +2 | −2 | [L63](Challenge.lean#L63-L66) |
| [y, 8th, psi](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7643) | $D_z=1$, $\beta_x=1/2$ | −1 | +1 | [L69](Challenge.lean#L69-L72) |

For example, the [fourth y equality](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7639) is

```lean
((yVolumeIntegralExprs C P U_DG).dg_volume_integral_Bx_3) = 4 * (yFluxExprs C P U).flux_Bx
```

The [flux](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L127-L135) includes $+\beta_x B_y$, while the [volume integrand](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L6721-L6753) uses the opposite sign. For $B_y=1$ and $\beta_x=1/2$, the flux is $+1/2$ and the integrand is $-1/2$ throughout the reference square. Its area is 4, so the [volume sum](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L6930-L6932) is $-2$ and four times the flux is $+2$.

The [third x equality](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7489) has a similar sign reversal between the [flux](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L80-L92) and the [integrand](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L5822-L5823) for $\beta_x D_z$. Its two sides are $+2$ and $-2$.

## What Lean checks

Lanyon’s [x proof script](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7498-L7521) and [y proof script](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7647-L7670) each left three goals open. A failing script alone cannot establish that a statement is false.

[**LanyonStatement.lean**](LanyonStatement.lean#L1959-L2211) retains the definitions needed for both sides, the construction of the constant modal state and all 24 equalities. It expresses the three arguments of each theorem as universal quantifiers and omits the attempted proofs.

[**Challenge.lean**](Challenge.lean) proves each negation three ways. For example, the y-direction proof assumes the full statement, specializes it to a concrete input and selects equality four with `(h origin inputBy params).2.2.2.1`. The tactic `norm_num` evaluates the expressions and closes the contradiction. No Lanyon theorem is imported as an assumption.

## Reproduce the challenge

From the repository root, use Python 3.9+, Git, a C11 compiler and [Elan](https://github.com/leanprover/elan). The first two checks use the [included snapshots](upstream/). The Lean setup downloads the pinned dependencies. The final two commands fetch the [pinned GR Maxwell revision](audit/revisions.json) into temporary directories.

```sh
# Compare the two quoted theorems and all 24 equalities with the originals.
python3 check_source.py

# Reproduce the six failed equalities in C.
cc -std=c11 -O2 maxwell_test.c -lm -o maxwell-test && ./maxwell-test

# Prove both negations in Lean.
MATHLIB_NO_CACHE_ON_UPDATE=1 lake update
lake exe cache get $(awk '/^import Mathlib/ {print $2}' LanyonStatement.lean)
lake build Challenge

# Check the two specification errors in Lean and C.
lake env python3 audit/spectrum/check_spectrum.py
lake env python3 audit/stages/check_stages.py
```

Success means the counterexamples were reproduced. [GitHub Actions](https://github.com/Deicyde/Lanyon-Audit/actions/workflows/challenge.yml) runs all four checks. The project pins [Lean 4.37.0-rc2](lean-toolchain) and [Mathlib `f5b7d33`](lakefile.toml). Each of the six `#print axioms` reports in the challenge should list only `propext`, `Classical.choice` and `Quot.sound`.

### Reproduce the numbers in C

To skip the Lean setup, run the `cc` command above and then the following two commands. The volume test checks all six pairs within $10^{-12}$. The other tests check the wave speeds and stage outputs on inputs accepted by Lanyon’s validators.

```sh
python3 audit/spectrum/check_spectrum.py --c-only
python3 audit/stages/check_stages.py --c-only
```

## What the passing theorems establish

The [full audit](audit/) covers 106 Lean files across seven solver repositories, including 3,644 theorem declarations and 212 lemmas. In [our classification](audit/substance/), 598 of 3,634 passing statements are type witnesses or self-comparisons. The division of other statements into restricted and general properties reflects our judgment about their hypotheses.

[Original source replay](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427) · [Independent Lean proofs](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50684107262)

The upstream source and extracted definitions are copyright 2026 Lanyon AI Inc. and distributed under the [MIT license](LICENSE). This is an independent reproduction.
