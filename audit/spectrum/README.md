# A wave speed that the 1D GR Maxwell tables miss

The published x-flux Jacobian has an eigenvalue of **1/2** at an input where every reported wave speed has magnitude **1/4 or zero**. Both [upstream Lean theorems](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L462-L533) pass on the published definitions. The hyperbolicity statement asks for real numbers equal to entries of a real-valued list. The stability statement compares two lists that agree. Neither statement relates those entries to the Jacobian.

## The discrepancy in the Racket specification

The [state and parameter assumptions](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L11) allow zero shift, $c=\chi=\gamma=1$ and any $\alpha>0$. With these choices the [flux](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L12-L30) in the $(D_x,\phi)$ coordinates is $(\phi,\alpha D_x)$. A change in just these two coordinates leaves all other flux components unchanged. The two characteristic speeds of this part of the system solve $\lambda^2=\alpha$.

The [wave-speed table](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L31-L43) gives only $0$ and $\pm\alpha$. The [HLL estimates](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L124-L129) give $[-\alpha,\alpha]$ when the two states have the same lapse and zero shift. For $0<\alpha<1$, the positive speed $\sqrt{\alpha}$ exceeds that upper endpoint. The Lean proof below checks the specific case $\alpha=1/4$.

## The witness

Set `c = chi = gamma = 1`, `alpha = 1/4`, and all remaining state coordinates to zero. Let the direction `v` have `Dx = 2`, `phi = 1`, and ten zero entries. The [published Jacobian](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L188-L396) acts on these two coordinates by

```text
[  0   1 ] [ 2 ]   [  1  ]       [ 2 ]
[ 1/4  0 ] [ 1 ] = [ 1/2 ] = 1/2 [ 1 ].
```

[The Lean proof](Spectrum.lean) checks all twelve rows and a nonzero component of the direction. It also checks the original flux along the whole line through the base state in direction `v`. At displacement `t v`, the flux is exactly `(t/2) v`. The [speed table](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L132-L150) and [eigenvalue table](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_1d.lean#L437-L455) agree entry by entry. Every magnitude is strictly below 1/2.

[The C test](spectrum_test.c) checks that Lanyon’s [input validators](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_hyperbolic_maxwell_1d.c#L25-L58) accept both endpoints at `t = 0, 1` and the parameters. It checks the flux difference, all twelve speeds and the [HLL speed estimates](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_hyperbolic_maxwell_1d.c#L665-L705) of −1/4 and 1/4. This example establishes an underestimated speed. It does not establish instability of a complete time integration.

## Reproduce

After the [repository setup](../../README.md#reproduce-the-challenge), run this command from the repository root.

```sh
lake env python3 audit/spectrum/check_spectrum.py
```

[The runner](check_spectrum.py) reads the two files at the [pinned revision](../revisions.json) from Git. It compiles the C test with the original implementation, renaming its main function. It appends the Lean proof to the complete original Lean file in a temporary directory and checks all declarations and their axiom dependencies with [the audit runner](../check.py). Pass `--clones DIR` to read the commit from an existing `DIR/GeneralRelativisticMaxwell` checkout. To run only the C test, use `python3 audit/spectrum/check_spectrum.py --c-only`.
