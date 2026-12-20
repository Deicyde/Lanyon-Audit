# Two C routines read the same DG coefficients in opposite orders

At the midpoint of the left face, **all 26 two-coordinate DG implementations** in the six [pinned repositories](../../revisions.json) give different values for the same modal state. Both tests below evaluate the first field at $(\xi,\eta)=(-1,0)$.

| Polynomial under the face convention | Nonzero coefficients | C face reconstruction | C point evaluation |
|---|---|---:|---:|
| $2+\xi$ | Mode 0 = 2, mode 1 = 1 | 1 | 2 |
| $2+\eta$ | Mode 0 = 2, mode 2 (P1) or 3 (P2) = 1 | 2 | 1 |

## Where the discrepancy enters

For degree-one linear advection, the [Racket face specification][r1] gives $f_0-f_1+\eta(f_2-f_3)$. The [C face routine][face1] implements this formula. The [C point evaluator][eval1] multiplies $f_1$ by $\eta$ and $f_2$ by $\xi$, as the [basis functions][basis] show. The two calls use the same state structure and the same reference coordinates.

The [degree-two Racket trace][r2] and [C face routine][face2] agree on these tests too. The [degree-two point evaluator][eval2] exchanges the roles of modes 1 and 3. The [Lean face theorem][lean] checks reconstruction alone. This is a C interface inconsistency, separate from the mathematical errors in the volume or speed specifications. The test makes no assumption about whether a simulation driver uses the point evaluator.

[jasisz reported the ordering discrepancy on September 9, 2026](https://github.com/lanyonai/AdvectionDiffusion/issues/7) for earlier AdvectionDiffusion and BurgersEquation revisions. This check reproduces it on the December revisions and extends the comparison to four other repositories.

## Reproduce

From the audit repository root, with the six solver clones under one directory, run

```sh
python3 audit/specs/faces/check.py --clones /path/to/clones
```

[The test](check.py) compiles the pinned C blobs with the example driver renamed, checks Lanyon’s parameter and output-state validators and requires both discrepancies in each file. For systems with an energy field, its constant mode is 1. Other unlisted field coefficients are zero.

| Repository | P1 and P2 files tested | Field |
|---|---:|---|
| AdvectionDiffusion | 6 | f |
| BurgersEquation | 6 | f |
| CompressibleEuler | 4 | rho |
| ElectrostaticVlasov | 2 | f |
| IdealMHD | 4 | rho |
| MaxwellEquations | 4 | Ex |

[r1]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/linear_advection_2d_dg_p1.rkt#L59-L75
[face1]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/linear_advection_2d_dg_p1.c#L687-L701
[eval1]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/linear_advection_2d_dg_p1.c#L872-L885
[basis]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/linear_advection_2d_dg_p1.c#L650-L662
[r2]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/linear_advection_2d_dg_p2.rkt#L59-L72
[face2]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/linear_advection_2d_dg_p2.c#L695-L715
[eval2]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/linear_advection_2d_dg_p2.c#L1015-L1033
[lean]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_2d_dg_p1.lean#L883-L905
