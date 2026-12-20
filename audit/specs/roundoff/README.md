# A positive HLL speed gap rounds to zero in C

The same binary64 input triggers NaN density waves in **21 energy-based Euler and MHD kernels**, across all 36 coordinate directions. This is a floating-point failure. In exact arithmetic the represented input has positive pressure and the two HLL speeds are distinct.

On August 17, 2026, jasisz reported a [related cancellation case](https://github.com/lanyonai/CompressibleEuler/issues/2) for an earlier Euler Lax–Friedrichs implementation. There the computed internal energy became negative. The example below tests the December HLL routines with a small input whose computed internal energy becomes zero.

## The input and control

Use identical left and right states with density 5, normal momentum 1, adiabatic index 2 and zero transverse momentum and magnetic field. Set both cleaning parameters to 1 where applicable, with the cleaning field zero. The C energy is the binary64 number nearest decimal 0.1.

| Quantity | Failing case | Control |
|---|---|---|
| Energy in hexadecimal | `0x1.999999999999ap-4` | `0x1.999999999999bp-4` |
| Pressure computed in C | 0 | Positive |
| HLL speeds in C | Both 0.2 | Distinct |
| Both density waves | NaN | 0 |
| Upstream wave consistency | Fails | Passes |

The control raises only the energy by one representable step. Both cases pass the published state and parameter validators.

The stored energy in the failing case is exactly $3602879701896397/36028797018963968$. Subtracting the exact kinetic energy $1/10$ gives pressure $1/180143985094819840>0$. With zero magnetic field the fast speed equals the acoustic speed. The published HLL formula therefore gives an exact gap of $2\sqrt{2p/5}>0$. Identical inputs yield zero waves.

In binary64, the [Euler routine][euler] evaluates `0.5 * (1.0 / 5.0)` to the same number as the stored energy. Subtraction gives zero. The two speeds coincide, so the density wave expression divides zero by zero. The [MHD][mhd] and [cleaning MHD][clean] routines have the same problem. The [upstream C consistency check][check] then returns false. The [Lean equal-state identity][lean] concerns real arithmetic and remains valid.

## Reproduce

From the repository root, supply a directory containing `CompressibleEuler` and `IdealMHD` Git clones with the [pinned commits](../../revisions.json).

```sh
python3 audit/specs/roundoff/check.py --clones /path/to/parent
```

[The test](check.py) uses Python fractions for the exact pressure and compiles each original C implementation with `-O2 -fno-fast-math -ffp-contract=off`. It checks the wave routines and validators in each direction. The example assumes binary64 and normal round-to-nearest evaluation. It does not measure frequency in simulations.

[euler]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/implementations/compressible_euler_1d.c#L239-L269
[mhd]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/implementations/ideal_mhd_1d.c#L374-L404
[clean]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/implementations/hyperbolic_ideal_mhd_1d.c#L404-L442
[check]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/implementations/compressible_euler_1d.c#L283-L299
[lean]: https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/proofs/compressible_euler_1d.lean#L417-L434
