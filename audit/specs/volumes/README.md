# DG volume comparison across six repositories

Of **50 C files and 600 sampled modal states**, the sole output that exceeded the absolute tolerance of $10^{-12}$ was the [degree-one Vlasov velocity term for mode 3 of f](../vlasov/). Its separate positive-distribution example gives 0 in place of 4/3.

| Repository | P1 and P2 files | States tested | Files with a discrepancy |
|---|---:|---:|---:|
| AdvectionDiffusion | 12 | 144 | 0 |
| BurgersEquation | 12 | 144 | 0 |
| CompressibleEuler | 8 | 96 | 0 |
| ElectrostaticVlasov | 2 | 24 | 1 |
| IdealMHD | 8 | 96 | 0 |
| MaxwellEquations | 8 | 96 | 0 |

## How the reference is constructed

[The checker](check.py) draws 12 reproducible coefficient sets per file, restarting with seed 4357. It evaluates the input polynomial in Python. For degree $p$, mode $i+(p+1)j$ denotes $P_i(\xi)P_j(\eta)$ in two coordinates, using the [face convention](../faces/). In one coordinate, mode $i$ denotes $P_i(\xi)$.

At each tensor-product Gauss–Legendre node, the test calls the same file’s physical flux routine. It independently sums the flux times the test-function derivative using $p+1$ nodes per coordinate. For example, the velocity calculation for a two-coordinate state uses

$$
V_{ij}=\sum_{a,b} w_a w_b F_v(U(\xi_a,\eta_b))P_i(\xi_a)P'_j(\eta_b).
$$

Every physical coordinate supplied to the C routines stays fixed at 0.75. The checker runs the parameter and nodal-state validators, initializes the flux and volume output fields to NaN before each call and compares every direction, component and mode. It fails on a nonfinite result, an unexpected mismatch or a missing expected mismatch.

## Scope

This is a sampled comparison of the released C volume routines against quadrature using the released C physical flux. A shared flux error can escape detection. The check does not execute the Racket modal generators, establish exact integration of nonlinear fluxes, test physical coordinate variation within cells or certify a full solver. The sampled states probe the formulas and can include nonphysical variations, such as a velocity-dependent electric field. The separate Vlasov witness uses a constant field.

From the audit repository root, with the six [pinned revisions](../../revisions.json) available in clones under one directory, run

```sh
python3 audit/specs/volumes/check.py --clones /path/to/clones
```
