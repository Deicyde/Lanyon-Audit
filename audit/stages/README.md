# Seven GR Maxwell stage functions mix up Dy and Dz

At [Lanyon’s GR Maxwell revision `10b2644`][pin], the second stage of SSP-RK3 uses `Dz1_rhs` to update **both** `Dy` and `Dz`. On the input below, the 2D x, y and source functions and the 3D x, y, z and source functions all return **Dy = 1/4**. The [standard three-stage SSP-RK3 update](https://gkeyll.readthedocs.io/en/latest/dev/ssp-rk.html#ssp-rk3) applied componentwise gives **Dy = 0**.

```text
Componentwise    3/4 Dy₀ + 1/4 (Dy₁ + dt · RHS₁.Dy)
Published        3/4 Dy₀ + 1/4 (Dy₁ + dt · RHS₁.Dz)
```

The [2D degree-1 DG variant][control] uses the componentwise formula. The mix-up appears in the [2D Racket specification][r2], [Lean definition][l2] and [C implementation][c2], and likewise in [3D Racket][r3], [Lean][l3] and [C][c3].

## The seven occurrences in the Racket specifications

Each link points to the second-stage update for `Dy`. In each case, the next line also uses `Dz1_rhs` to update `Dz`.

```racket
`(+ (* 0.75 Dy0) (* 0.25 (+ Dy1 (* dt Dz1_rhs))))
```

| Model | x | y | z | Source |
|---|---|---|---|---|
| 2D | [Line 313](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_2d.rkt#L313) | [Line 345](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_2d.rkt#L345) | — | [Line 378](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_2d.rkt#L378) |
| 3D | [Line 439](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L439) | [Line 471](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L471) | [Line 503](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L503) | [Line 536](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L536) |

## Why the Lean tests pass

[StageConsistency][zero-step] sets `dt = 0`. [StageEquilibriumPreservation][zero-rhs] sets every right-hand side to zero. Either choice cancels the term with the wrong component. All 14 corresponding stage theorems hold. The example shows what their hypotheses leave untested.

## Reproduce from the repository root

```sh
lake env python3 audit/stages/check_stages.py
```

For C alone, run `python3 audit/stages/check_stages.py --c-only`. Add `--clones /path/to/parent` to read an existing `GeneralRelativisticMaxwell` clone. The default fetches the pinned commit into a temporary directory.

The [C test](stage_test.c) checks the upstream state and parameter validators before calling all seven functions. The [Lean generator](check_stages.py) copies the upstream input types and complete SSP-RK3 namespace verbatim, rechecks the original theorems, then proves the seven discrepancies and checks their axiom dependencies. Success means the mismatch was reproduced.

Both tests use the origin, `c = dt = 1`, and three states with `alpha = 1` and `Dz = 0, 1, 1/2` respectively. Each supplied right-hand side has `Dz = 1`. All other fields are zero. This tests the stage functions with supplied derivatives. Whether a particular Maxwell simulation reaches this input is a separate question.

[pin]: https://github.com/lanyonai/GeneralRelativisticMaxwell/tree/10b264433d1c34bd6947af270109a79491fb772c
[control]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d_dg_p1.lean#L4698-L4700
[r2]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_2d.rkt#L312-L314
[l2]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d.lean#L3684-L3686
[c2]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_maxwell_2d.c#L2081-L2083
[r3]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/specifications/gr_maxwell_3d.rkt#L438-L440
[l3]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_3d.lean#L5332-L5334
[c3]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/implementations/gr_maxwell_3d.c#L3045-L3047
[zero-step]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d.lean#L3941-L3946
[zero-rhs]: https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_maxwell_2d.lean#L4214-L4232
