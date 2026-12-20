# Equal states produce NaN waves at zero speed

**50 specifications, 100 directional cases.** Every tested Lax–Friedrichs wave formula for the scalar field `f` divides a zero flux jump by a zero speed on the inputs below. The published C validators accept the states and parameters. Both `wave_f` outputs become `NaN`, and Lanyon’s own `waves_consistent` returns false. With a unit speed bound, the same checks give two zero waves and return true.

| Model | Files | Directions across files | Equal inputs on both sides | Unit-speed control |
|---|---:|---:|---|---|
| [Advection–diffusion][a] | 21 | 36 | $f=1$, all advection velocities zero | Set velocities to 1 |
| [Burgers][b] | 21 | 36 | $f=0$ | Set $f=1$ |
| [Electrostatic Vlasov][v] | 8 | 28 | $f=q=m=1$, velocities and electric fields zero | Set velocities and fields to 1 |

All spatial coordinates are zero. Diffusion and viscosity coefficients are one in isotropic models and the identity matrix in tensor models. Thus the failure persists with positive definite diffusion. Each direction in each file counts once, including repeated routines across solver variants.

## What fails

Both waves contain the quotient $(F_R-F_L)/a_{\max}$. Equal inputs make the numerator zero. When the wave speed bound also vanishes, these expressions supply no branch for resolving $0/0$. For example, the [Burgers C routine][bc] computes this quotient even at $f_L=f_R=0$. Its [consistency predicate][test] then compares NaN magnitudes to a tolerance.

The [corresponding Lean theorem][lean] states that both waves vanish for equal inputs. Lean’s `Real` arithmetic defines division by zero to return zero. That theorem holds under its own definitions. The C test demonstrates a failure of the corresponding floating-point property. It does not show how a complete simulation handles this interface or whether the failure propagates.

## Prior reports and reproduction

[ilerik reported advection on July 30](https://github.com/lanyonai/AdvectionDiffusion/issues/4). On August 18, jasisz showed [a Burgers sonic point with two reconstructed zeros](https://github.com/lanyonai/AdvectionDiffusion/issues/4#issuecomment-5334195906) and reported [the Vlasov division](https://github.com/lanyonai/ElectrostaticVlasov/issues/1). [jsmorph filed the standalone Burgers issue on September 9](https://github.com/lanyonai/BurgersEquation/issues/2).

[Courant Kernel](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/benchmarks/lanyon/lf_audit/README.md) also tested 72 advection and Burgers directions. Our [December checks](../../revisions.json) cover those two families and 28 Vlasov directions, each with a unit-speed control.

From the audit root, with the three pinned repositories under `DIR`, run

```sh
python3 audit/specs/zero/check.py --clones DIR
```

[The script](check.py) uses the [restricted reader](../source.py) to expand the Racket data. It evaluates the input assumptions, both speed bounds and the `f` component of each wave, distinguishing $0/0$ from a nonzero numerator over zero. Then it compiles each pinned C file with a small driver using `cc -std=c11 -O2 -fno-fast-math -ffp-contract=off`. Success requires reproducing the failure and passing the control for every direction. The results describe the tested floating-point environment.

[a]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/linear_advection_1d.rkt#L26-L38
[b]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications/inviscid_burgers_1d.rkt#L26-L38
[v]: https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications/es_vlasov_1x1v.rkt#L33-L63
[bc]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/implementations/inviscid_burgers_1d.c#L187-L199
[test]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/implementations/inviscid_burgers_1d.c#L211-L222
[lean]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/proofs/inviscid_burgers_1d.lean#L238-L262
