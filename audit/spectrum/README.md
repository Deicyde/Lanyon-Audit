# The 1D GR Maxwell flux and speed table disagree

**Prior report.** On August 18, 2026, [jasisz identified the same $D_x$ and $\phi$ block](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1) in the July release. Lines 4–43 of the [July specification](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/b13da44d9e93e9f3c8dbdab48590fc2e08a8bff3/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L43) and the [December specification](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_hyperbolic_maxwell_1d.rkt#L4-L43) are identical. The earlier solver used Lax–Friedrichs. The December release uses HLL. The proof and C test here reproduce the inconsistency on that later release.

On December 15, [demirelo’s Courant Kernel check](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/docs/GR-FLUX-CHECK.md) used the same lapse and shift in the 3D x flux. Its vector $(1,1/2)$ is proportional to our $(2,1)$, giving the same **1/2 versus 1/4** comparison. That check verified the two-component arithmetic in Lean and probed the compiled flux. Here we also check all twelve rows of Lanyon’s 1D Lean Jacobian and the HLL interval in C.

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

[The C test](spectrum_test.c) checks that Lanyon’s [input validators](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_hyperbolic_maxwell_1d.c#L25-L58) accept both endpoints at `t = 0, 1` and the parameters. It checks the flux difference, all twelve speeds and the [HLL speed estimates](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_hyperbolic_maxwell_1d.c#L665-L705) of −1/4 and 1/4. This calculation compares the formulas as published. It does not settle which one should change or whether a complete simulation becomes unstable.

[The original reporter’s follow-up](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1#issuecomment-5327779112) points out that the lapse enters one off-diagonal flux term. In the zero-shift example, inserting the same factor into the other term would give speeds $\pm\alpha$, consistent with the table. That observation alone cannot determine the intended equations at general lapse and shift.

## Reproduce

After the [repository setup](../../CHALLENGE.md#reproduce-the-challenge), run this command from the repository root.

```sh
lake env python3 audit/spectrum/check_spectrum.py
```

[The runner](check_spectrum.py) reads the two files at the [pinned revision](../revisions.json) from Git. It compiles the C test with the original implementation, renaming its main function. It appends the Lean proof to the complete original Lean file in a temporary directory and checks all declarations and their axiom dependencies with [the audit runner](../check.py). Pass `--clones DIR` to read the commit from an existing `DIR/GeneralRelativisticMaxwell` checkout. To run only the C test, use `python3 audit/spectrum/check_spectrum.py --c-only`.
