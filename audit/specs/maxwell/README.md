# The Maxwell HLL interval excludes a cleaning wave

At $c=\chi=2$ and $\gamma=1$, a wave propagates at speed **4** in the published flux. The [speed table][table] agrees. The [HLL solver][hll] uses **[−2, 2]**. The [parameter assumptions][parameters] and [C validator][validator] allow this input.

On August 18, 2026, jasisz reported [the same conflict with the earlier Lax–Friedrichs coefficient](https://github.com/lanyonai/MaxwellEquations/issues/2). The December release uses HLL. This audit checks the conflict in all seven perfectly hyperbolic variants, across twelve coordinate directions.

## Calculation

With the other fields zero, the [x-flux][flux] on $(E_x,\phi)$ is $(c^2\chi\phi,\chi E_x)=(8\phi,2E_x)$. For every real $t$,

$$
F(2t,t)=(8t,4t)=4(2t,t).
$$

Hence $(2,1)$ extended with zeros is a nonzero eigenvector with eigenvalue 4. The seven ordinary variants without the two cleaning fields serve as controls at $c=2$.

The [HLL speed estimates][hll] use only $|c|$. This interval fails to enclose the characteristic speeds, a [standard criterion for choosing the two HLL estimates](https://www.clawpack.org/riemann_book/html/Approximate_solvers.html). This example does not determine whether a particular simulation will diverge.

## Why the published checks pass

[`xWaveStability`][stability] compares the speed table with the listed eigenvalues. It never compares either one with the [HLL interval][bounds]. Here the entry of 4 agrees with the flux. The separate [GR Maxwell discrepancy](../../spectrum/) arises between the flux and the table itself.

[Bounds.lean](Bounds.lean) checks the flux on the entire line, admissibility inequalities, and the incompatible speeds for 1D. [The script](check.py) tests the Racket flux on every coordinate basis vector at the witness parameters in all 14 files. For each cleaning variant and axis it checks the C flux, [the listed speed][ctable] and [the HLL endpoints][chll] on the states at $t=0,1$.

From the repository root, after [Lean setup](../../../CHALLENGE.md#reproduce-the-challenge), run

```sh
lake env python3 audit/specs/run.py --group maxwell --lean
```

[parameters]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications/hyperbolic_maxwell_1d.rkt#L7-L11
[flux]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications/hyperbolic_maxwell_1d.rkt#L12-L20
[table]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications/hyperbolic_maxwell_1d.rkt#L21-L29
[hll]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications/hyperbolic_maxwell_1d.rkt#L79-L82
[validator]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/implementations/hyperbolic_maxwell_1d.c#L42-L51
[stability]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_1d.lean#L331-L355
[bounds]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_1d.lean#L989-L1016
[ctable]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/implementations/hyperbolic_maxwell_1d.c#L140-L151
[chll]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/implementations/hyperbolic_maxwell_1d.c#L518-L548
