# Pressure and wave-speed checks for Euler and ideal MHD

These tests cover all 14 [Euler variants][euler] and all 14 [MHD variants][mhd] at the pinned December revisions. They check each coordinate direction. The examples below use x. Unless specified, density is 1, the adiabatic index is 2, both cleaning parameters are 1 and all other state entries are zero.

**Prior reports.** On earlier revisions, jasisz identified [the missing stationary mode](https://github.com/lanyonai/IdealMHD/issues/1) on August 27, 2026, [missing cleaning waves in the Lax–Friedrichs bound](https://github.com/lanyonai/IdealMHD/issues/2) on August 31 and [a defective flux Jacobian](https://github.com/lanyonai/IdealMHD/issues/4) on September 6 across the three 1D–3D cleaning models. The Jacobian check below uses the same positive-pressure resonance as issue #4. The December solver uses HLL.

jsmorph explained the limited hyperbolicity statements in [Euler on August 19](https://github.com/lanyonai/CompressibleEuler/issues/4) and [MHD on August 31](https://github.com/lanyonai/IdealMHD/issues/3). The checks here include the December DG variants where applicable.

## Positive-pressure cells produce a negative-pressure face

On August 18, 2026, [jasisz gave a three-cell Euler example](https://github.com/lanyonai/CompressibleEuler/issues/3#issuecomment-5333142299) from a double rarefaction simulation. All three cells had positive internal energy and the reconstructed face had negative internal energy, even in exact arithmetic. Here we use simple fractions, prove the Euler pressures in Lean and test the same inputs in MHD.

The [componentwise minmod reconstruction][minmod] can generate a state outside the domain of the [acoustic square root][gas]. With zero magnetic field, pressure is $p=E-m^2/(2\rho)$ for this choice of adiabatic index.

| State | Density | x momentum | Total energy | Pressure |
|---|---:|---:|---:|---:|
| Left cell | 1 | 0 | 5/8 | 5/8 |
| Center cell | 1 | 1 | 5/8 | 1/8 |
| Right cell | 1 | 2 | 5/2 | 1/2 |
| **Center cell’s right face** | **1** | **3/2** | **5/8** | **−1/2** |

Minmod selects a slope of 1 for momentum and 0 for density and energy. The resulting face passes the state validator. Feeding it to the wave-speed routine requires the square root of −1. The [C reconstruction][minmod-c] and [wave-speed routine][gas-c] reproduce the face and a NaN on all **nine finite-volume variants** of full Euler, ordinary MHD and MHD with cleaning. A caller could add a pressure check or fallback before using this face. The test calls the two published routines in sequence.

[Pressure.lean](Pressure.lean) checks all four pressures using the published 1D Euler reconstruction. The upstream [constant][const] and [common-slope][linear] theorems do not require positivity on this stencil.

## Validators accept negative pressure directly

In August, [jsmorph described the Euler pressure requirement](https://github.com/lanyonai/CompressibleEuler/issues/4) and [jasisz gave an MHD counterexample](https://github.com/lanyonai/IdealMHD/issues/1). On December 10, [thinkthoughts proved an Euler counterexample](https://github.com/lanyonai/CompressibleEuler/issues/5) with the same density, momentum and energy as the test below and $\gamma=7/5$.

The input-domain gap extends to all **21 variants** with energy, including DG. Take $m=2$ and $E=1$. The [Euler][gas] and [MHD][clean] assumptions accept the state even though $p=-1$. The acoustic radicand is −2 and C returns a NaN. This second test starts with unphysical pressure. The stencil above starts with physical cell states.

## A cleaning model without a complete eigenbasis

In the [nine-state MHD flux][clean], take $B_x=1/2$ and $E=5/8$, so $p=1/2$. The x-flux Jacobian $J$ acts on increments in the order $(\rho,m_x,E,B_x,\psi)$ by

```text
J(r, m, e, b, s) = (m, e − b, m, s, b).
```

The four omitted coordinates stay zero. For $v=(1,1,1,0,0)$ and $w=(-1,0,-1,-2,-2)$ we have **Jv = v** and **Jw = w + v**. Thus the nonzero vector $v$ lies in both the kernel and the image of $J-I$. A diagonalizable matrix cannot have this property. Real eigenvalues alone therefore cannot establish strong hyperbolicity at this state.

[Jordan.lean](Jordan.lean) checks these two identities on all nine rows of the [published 1D Jacobian][jac]. The Racket check differentiates the original flux independently in **all seven cleaning variants**. It also checks the allowed endpoint $c_h=0$ at rest with $E=1/8$, where the flux Jacobian maps the unit $\psi$ direction to the unit $B_x$ direction and then to zero.

## HLL misses both cleaning waves

At rest with $E=1/8$ and $B=0$, the [cleaning flux][clean] sends $(B_x,\psi)$ to $(\psi,B_x)$ in those coordinates. Its derivative has speeds **−1 and +1**, which also appear in the [published table][clean-table]. The ordinary fast speed here is only 1/2. For identical left and right states, the [HLL estimates][clean-hll] and [C routine][clean-c] return **[−1/2, +1/2]** in all seven cleaning variants. This demonstrates a missing bound, without drawing a conclusion about a full simulation.

## The ordinary MHD table omits a stationary mode

For $m_x=2$ and $E=5/2$, pressure is 1/2. In the [eight-state conservative flux][ordinary], the normal magnetic flux vanishes identically. At this state every other flux component has zero derivative with respect to $B_x$. Therefore $J e_{B_x}=0$. Yet the [eight listed speeds][ordinary-table] are **1, 2, 2, 2, 2, 2, 2, 3**, and the [HLL interval][ordinary-hll] is **[1, 3]** in all seven ordinary MHD variants.

This discrepancy concerns the **full eight-dimensional Jacobian**. A divergence-free formulation that fixes the normal magnetic field removes this direction. The [Lean eigenvalue list][ordinary-lean] describes eight entries. Its [hyperbolicity and stability checks][claims] ask for real witnesses and comparisons of matching expressions. Neither connects that list to the Jacobian.

## Reproduce

Run from the repository root with a parent directory containing Git clones named `CompressibleEuler` and `IdealMHD` with the [pinned commits](../../revisions.json).

```sh
python3 audit/specs/fluids/check.py --clones /path/to/parent
lake env python3 audit/specs/fluids/check.py --clones /path/to/parent --lean
```

[The checker](check.py) evaluates the extracted Racket expressions with rational arithmetic and computes directional derivatives by the product and quotient rules. It compiles the original C file for each variant and tests validators, speed lists, HLL endpoints and the applicable minmod reconstructions. The Jordan identities use exact differentiation and the 1D Lean proof. The C probes check speeds and reconstructions. All 14 Euler variants also serve as positive-pressure controls for both acoustic eigenvectors and HLL endpoints, including seven isothermal variants. These are targeted tests of the named formulas.

[euler]: https://github.com/lanyonai/CompressibleEuler/tree/baea23e8c0e076bf40f709b1842ee8a7b9819177/specifications
[mhd]: https://github.com/lanyonai/IdealMHD/tree/894591c153dc506f7e852836cac6acc8af13c9c7/specifications
[minmod]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/specifications/compressible_euler_1d.rkt#L80-L86
[gas]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/specifications/compressible_euler_1d.rkt#L8-L22
[minmod-c]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/implementations/compressible_euler_1d.c#L551-L575
[gas-c]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/implementations/compressible_euler_1d.c#L89-L104
[const]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/proofs/compressible_euler_1d.lean#L801-L809
[linear]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/proofs/compressible_euler_1d.lean#L834-L855
[clean]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/hyperbolic_ideal_mhd_1d.rkt#L8-L26
[clean-table]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/hyperbolic_ideal_mhd_1d.rkt#L27-L45
[clean-hll]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/hyperbolic_ideal_mhd_1d.rkt#L127-L150
[clean-c]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/implementations/hyperbolic_ideal_mhd_1d.c#L612-L667
[jac]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/hyperbolic_ideal_mhd_1d.lean#L176-L340
[ordinary]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_1d.rkt#L8-L25
[ordinary-table]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_1d.rkt#L26-L46
[ordinary-hll]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_1d.rkt#L121-L144
[ordinary-lean]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_1d.lean#L319-L352
[claims]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_1d.lean#L359-L392
