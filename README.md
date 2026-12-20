# A Lean counterexample to Lanyon’s GR Maxwell volume identity

**A constant state gives +2 on the left and −2 on the right.** This repository proves the negation of `xVolumeIntegralLinearityPreservation` in Lanyon’s two-dimensional, degree-two, perfectly hyperbolic general-relativistic Maxwell discretization. The same discrepancy occurs in the published C implementation.

The result concerns [one theorem at commit `10b2644`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7521). It makes no claim about other methods or later revisions.

[Lean proof](Counterexample.lean#L1252-L1259) · [Original statement](upstream/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7487-L7498) · [C test](maxwell_test.c) · [Axiom report](lean-output.txt)

## The counterexample

The theorem builds a constant modal state and asserts twelve equalities. Its [third equality](Counterexample.lean#L1241) says that the first x-mode volume term for the z-component of the electric displacement equals four times its x flux. The factor four is the area of the reference square, where the derivative of the first x mode is one.

| Input | Value |
|---|---|
| Coordinates | $(0,0)$ |
| State | $D_z = 1$, $\alpha = 1$, $\beta_x = 1/2$. All other fields are zero. |
| Parameters | $c = 1$, $\chi = \gamma = 1/2$ |
| Modal coefficients | Mode zero holds the state above. All higher modes are zero. |

The [flux definition](upstream/gr_hyperbolic_maxwell_2d_dg_p2.lean#L80-L92) uses

$$F_x(D_z) = -c^2\big(\alpha B_y + (\beta_x D_z - \beta_z D_x)\big) = -1/2.$$

The [volume calculation](upstream/gr_hyperbolic_maxwell_2d_dg_p2.lean#L5822-L5823) reverses the sign of the shift term inside the parentheses. The integrand is therefore $+1/2$. The [quadrature sum](upstream/gr_hyperbolic_maxwell_2d_dg_p2.lean#L6115-L6117) gives $+2$, while $4F_x(D_z)=-2$. The discrepancy holds over the reals before floating-point rounding enters the calculation.

## Check the proof

[Counterexample.lean](Counterexample.lean) extracts the required definitions and turns the complete theorem statement into a universally quantified proposition named `PublishedClaim`. It omits the upstream proof. The independent proof assumes the claim for contradiction, specializes it to the state above, projects the third equality and closes the contradiction with `norm_num`.

With [Elan](https://github.com/leanprover/elan) installed, run these commands from the repository root.

```sh
lake update
lake exe cache get
lake env lean --setup=module.json -j2 -s65536 -DmaxRecDepth=8000 Counterexample.lean
```

The expected exit status is zero. The final `#print axioms` reports only `propext`, `Classical.choice` and `Quot.sound`. The larger recursion limit accommodates the generated volume definition.

The original check used Lean 4.37.0-rc2 in module mode and a Mathlib checkout based on [`f5b7d335d2`](https://github.com/leanprover-community/mathlib4/tree/f5b7d335d253ead4ba240b0748f9eb3c2f4855a3), with local changes confined to unrelated algebra files. The Lake configuration here pins the public base. The [recorded Lean output](lean-output.txt) comes from that original check.

## Check the source and run the C test

The two files in [upstream](upstream) are verbatim snapshots from [Lanyon’s repository](https://github.com/lanyonai/GeneralRelativisticMaxwell/tree/10b264433d1c34bd6947af270109a79491fb772c). The following checks work offline with Python 3.9+ and a C11 compiler.

```sh
python3 check_source.py
cc -std=c11 -O2 maxwell_test.c -lm -o maxwell-test
./maxwell-test
```

`check_source.py` checks both Git blob IDs, then reconstructs the Lean definitions and quantified statement from the upstream file and compares them with the proof file. The C test calls the original parameter and state validators before evaluating both sides. It exits successfully when it reproduces the discrepancy.

```text
x flux for Dz = -0.5
volume term = 2
4 times the flux = -2
```

The upstream source and extracted definitions are copyright 2026 Lanyon AI Inc and distributed under the [MIT license](LICENSE). This is an independent reproduction.
