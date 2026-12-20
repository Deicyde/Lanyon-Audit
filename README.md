# Lanyon audit

**Lean rejected two proofs in Lanyon’s GR Maxwell solver. [We proved both statements false in Lean](Challenge.lean#L38-L72).** Our [C test](maxwell_test.c) reproduces all six discrepancies using Lanyon’s code.

The [December 19, 2026 release](https://github.com/lanyonai/GeneralRelativisticMaxwell/commit/10b264433d1c34bd6947af270109a79491fb772c) introduced both claims and the Runge–Kutta error below, one day before [Lanyon’s announcement](https://x.com/lanyon_ai/status/2134688569302081550).

<a name="exact-theorems-published-by-lanyon"></a>
<a name="six-failed-equalities"></a>

## Two published claims that Lean rejects

Both [published statements](CHALLENGE.md#exact-theorems-published-by-lanyon) require twelve volume terms to equal four times the corresponding fluxes for every constant state. [Three equalities fail in each direction](CHALLENGE.md#six-failed-equalities).

| Lanyon’s original statement | One contradiction | Lean proof |
|---|---|---|
| [`xVolumeIntegralLinearityPreservation`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7498) | Equality 3 requires **+2 = −2** | [¬ PublishedXClaim](Challenge.lean#L38-L54) |
| [`yVolumeIntegralLinearityPreservation`](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7523-L7647) | Equality 4 requires **−2 = +2** | [¬ PublishedYClaim](Challenge.lean#L56-L72) |

Across seven repositories, [5 of 106 Lean files failed](audit/). One contained the two rejected proofs. The other four omitted required fields in [Maxwell](audit/#maxwellequations) and [IdealMHD](audit/#idealmhd).

<a name="two-gr-maxwell-specification-findings"></a>

## Two Racket specification errors the Lean proofs miss

| Specification | What goes wrong | Why the proofs pass |
|---|---|---|
| [GR Maxwell Runge–Kutta update](audit/stages/) | Seven functions update `Dy` with the derivative of `Dz`. Our example gives **1/4 instead of 0**. | The proofs set the time step or all derivatives to zero, erasing the error. |
| [Vlasov volume integral](audit/specs/vlasov/) | The mixed term uses the wrong coordinate. With $f=2+\xi$ and $q=m=E_x=1$, it returns **0 instead of 4/3**. | The proofs use constant inputs and check other output modes. |

## Which counterexamples were already reported?

Through December 20, 2026, we found **no earlier public report** of either rejected claim, the Runge–Kutta error, this Vlasov example, the [Vlasov eigenbasis problem](audit/specs/vlasov/#a-separate-limit-of-the-hyperbolicity-statement) or the missing fields.

jasisz had already reported [a similar coordinate error in advection](https://github.com/lanyonai/AdvectionDiffusion/issues/7) and [the GR wave-speed mismatch](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1). [See all prior reports and search scope](PRIOR-REPORTS.md).

## Reproduce the challenge

Check the original statements and run the six C comparisons locally.

```sh
python3 check_source.py
cc -std=c11 -O2 maxwell_test.c -lm -o maxwell-test && ./maxwell-test
```

[Lean setup and proofs](CHALLENGE.md#reproduce-the-challenge) · [GitHub Actions](https://github.com/Deicyde/Lanyon-Audit/actions/workflows/challenge.yml) · [Other six solvers](audit/specs/) · [Passing theorems](audit/substance/)
