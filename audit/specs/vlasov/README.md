# Vlasov P1 uses the wrong direction for a mixed volume term

For the [1x1v degree-one specification][spec], the velocity volume integral for mode 3 is **0** where the weak form gives **4/3**. The same discrepancy appears in [Lean][lean] and [C][c].

**Related report.** On September 9, 2026, [jasisz identified the same coordinate mix-up in a 2D advection volume term](https://github.com/lanyonai/AdvectionDiffusion/issues/7). That [scalar example](../scalars/#earlier-reports-and-the-december-revisions) gave the expected result when retested in December. We found no earlier public report of the Vlasov instance below. The [August Vlasov issue](https://github.com/lanyonai/ElectrostaticVlasov/issues/1) concerns division by zero in the wave calculation.

## A positive distribution with a nonzero slope

On the reference square $[-1,1]^2$, take $q=m=E_x=1$ and $f=2+\xi$. This distribution ranges from 1 to 3. The [basis and face formulas][basis] put its coefficients in the order $(2,1,0,0)$. The [velocity flux][flux] is $q E_x f/m=2+\xi$.

Mode 3 is $\xi\eta$. Its velocity derivative is $\xi$. The weak-form volume term is

$$
\int_{-1}^1\int_{-1}^1 \xi(2+\xi)\,d\xi\,d\eta=\frac43.
$$

The two-point Gauss rule in each variable integrates this polynomial exactly. Write $a=1/\sqrt{3}$ and let $F_{s,t}$ denote the flux at $(sa,ta)$. Lanyon’s [mode 3 expression][term] groups the samples by the **second** sign, just as in the x-direction formula above it.

| Weight | Sum | Result |
|---|---|---:|
| Published, $\eta$ | $a[(F_{-,+}+F_{+,+})-(F_{-,-}+F_{+,-})]$ | 0 |
| Required, $\xi$ | $a[(F_{+,-}+F_{+,+})-(F_{-,-}+F_{-,+})]$ | 4/3 |

The published [consistency][consistent] and [linearity][linear] theorems set all nonconstant coefficients to zero and inspect modes 0 and 2 respectively. Both statements hold. Neither inspects mode 3.

## What the checks cover

[The script](check.py) reads all eight pinned Racket specifications with the [restricted reader](../source.py). It compares fluxes and speed expressions in all 28 coordinate directions with the [fixed-field transport equation][pde]. Those formulas agree.

For the [degree-one][basis] and [degree-two][p2] DG files it tests every pair of unit coefficient vectors for $f$ and $E_x$, giving 16 and 81 pairs. It checks both fields on all four faces at the endpoints and midpoint, then compares every volume component with independent tensor Gauss sums at fixed $v_x=q=m=1$ with absolute and relative tolerances of $10^{-12}$. The only differing output is the degree-one velocity term above. These are algebraic probes. The positive witness uses a constant electric field.

[MixedMode.lean](MixedMode.lean) compares the released volume expression with a two-by-two Gauss sum using the released flux. [The C test](mixed_mode.c) checks the parameters and nodal states with Lanyon’s validators, then calls the same two numerical routines.

### A separate limit of the hyperbolicity statement

At $f=q=m=1$ and $E_x=0$ the published [two-state velocity Jacobian][jac] sends $(x,y)$ to $(y,0)$. Both eigenvalues are zero as listed. Every eigenvector lies on the first axis, so the matrix has no eigenbasis. The [hyperbolicity statement][hyp] checks that the listed values are real. The second lemma in [MixedMode.lean](MixedMode.lean) proves that any eigenvector has $y=0$. This observation concerns the augmented state $(f,E_x)$. If the field is held fixed, the scalar transport equation has only one state variable.

## Reproduce

Run from the repository root with a directory containing an `ElectrostaticVlasov` clone at the [pinned revision](../../revisions.json). The test reads Git objects and ignores local edits.

```sh
python3 audit/specs/vlasov/check.py --clones /path/to/clones
lake env python3 audit/specs/vlasov/check.py --clones /path/to/clones --lean
```

The second command repeats the numerical checks and appends the two lemmas to the full upstream P1 file in a temporary directory. It checks the resulting declarations and their axiom dependencies.

[spec]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v_dg_p1.rkt#L67-L144
[flux]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v_dg_p1.rkt#L7-L21
[basis]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v_dg_p1.rkt#L71-L99
[term]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v_dg_p1.rkt#L108-L142
[lean]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L1280-L1326
[c]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/implementations/es_vlasov_1x1v_dg_p1.c#L969-L1018
[consistent]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L1353-L1370
[linear]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L1391-L1408
[pde]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/README.md#L24-L32
[p2]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v_dg_p2.rkt#L67-L94
[jac]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L146-L165
[hyp]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L220-L225
