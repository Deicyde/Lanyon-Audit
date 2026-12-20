# Specification checks across six Lanyon repositories

We tested the **92 Racket specifications** outside GeneralRelativisticMaxwell at the [December 18–20, 2026 revisions](../revisions.json). The [GR Maxwell cases](../../README.md) are separate. These tests compare formulas with independent calculations and call the C routines on the same examples. The Lean witnesses below check specific identities over the reals.

**The most direct discrepancy is in ElectrostaticVlasov.** Integrating the published flux against the derivative of the mixed basis function gives **4/3** for a positive distribution. The specification and C routine give **0**. The published Lean tests inspect different modes. A second example starts with **three positive-pressure cells** in Euler or MHD. The reconstruction gives a face with pressure **−1/2**.

[Run the checks](#reproduction) · [GitHub Actions](https://github.com/Deicyde/Lanyon-Audit/actions/workflows/specifications.yml) · [Full Lean replay](../) · [Earlier reports](#earlier-reports)

## What we tested

| Pinned specifications | Files | Scope and result |
|---|---:|---|
| [AdvectionDiffusion][a] | 21 | [Four full-tensor variants](scalars/) accept diffusion with a negative direction. All 21 have a [zero-speed division](zero/). |
| [BurgersEquation][b] | 21 | [Four anisotropic variants](scalars/) admit the same tensor. Equal zero states give [NaN waves](zero/) in all 21. |
| [CompressibleEuler][e] | 14 | [Three finite-volume variants](fluids/) reconstruct negative pressure. The seven isothermal variants serve as controls in the acoustic checks. |
| [ElectrostaticVlasov][v] | 8 | [One P1 mixed volume term](vlasov/) differs from quadrature. All eight have [zero-speed divisions](zero/). |
| [IdealMHD][m] | 14 | [Six finite-volume variants](fluids/) reconstruct negative pressure. The speed checks distinguish ordinary MHD from the seven divergence-cleaning variants. |
| [MaxwellEquations][x] | 14 | [Seven divergence-cleaning variants](maxwell/) give a wave at 4 outside the interval [−2, 2]. The other seven provide controls. |

Counts refer to files, including repeated formulas across discretizations. Several findings overlap. The rows do not count distinct bugs or estimate how often a simulation would encounter them.

## Mathematical discrepancies

| Property tested | Witness and scope | Evidence |
|---|---|---|
| Vlasov mixed volume term | For $f=2+\xi$ and a constant electric field, the velocity integral for mode $\xi\eta$ is 4/3. The P1 formula returns zero. | [Derivation and C](vlasov/) · [Lean](vlasov/MixedMode.lean) |
| Maxwell HLL speed interval | The flux and the table agree on a speed of 4. The two HLL speed estimates are −2 and 2. | [All 12 directions](maxwell/) · [1D Lean](maxwell/Bounds.lean) |
| MHD cleaning waves | The published HLL interval [−1/2, 1/2] excludes both cleaning speeds, −1 and 1. | [Seven variants](fluids/#hll-misses-both-cleaning-waves) |
| Complete eigenbasis | At positive pressure and positive cleaning speed the MHD Jacobian satisfies $Jv=v$ and $Jw=w+v$ with $v\ne0$. This rules out diagonalizability. | [Flux derivative](fluids/#a-cleaning-model-without-a-complete-eigenbasis) · [1D Lean](fluids/Jordan.lean) |
| Full-state spectrum | In ordinary MHD the eight-state Jacobian has a stationary direction missing from the table. Fixing the normal magnetic field removes that direction. The augmented Vlasov system also has an eigenbasis caveat when the electric field varies as a state coordinate. | [MHD](fluids/#the-ordinary-mhd-table-omits-a-stationary-mode) · [Vlasov](vlasov/#a-separate-limit-of-the-hyperbolicity-statement) |

The HLL examples check whether the interval encloses characteristic speeds of the supplied flux. The published local stability comparisons do not impose this requirement on the HLL endpoints. None of these cases refutes a theorem that Lean accepted.

## Input conditions and implementation behavior

- **Pressure.** [Nine reconstructions](fluids/#positive-pressure-cells-produce-a-negative-pressure-face) turn positive cell pressures into a negative face pressure. The next C routine takes a square root of −1. [Lean checks the reconstructed 1D Euler pressures](fluids/Pressure.lean). Separately, all 21 energy-based variants admit a negative-pressure input directly.
- **Dissipation.** [Eight scalar specifications](scalars/) allow a symmetric tensor with positive diagonal entries but $g^\mathsf{T}Dg=-2$. The declared conditions alone do not imply dissipation. The flux implements the supplied tensor.
- **Division at zero speed.** [All 50 Lax–Friedrichs files](zero/) encounter $0/0$ on accepted equal inputs. In 100 directional tests both C waves for `f` were NaN and the upstream consistency predicate failed. All 100 unit-speed controls passed. Lean’s real division returns zero at a zero denominator.
- **Rounding.** In [21 energy-based kernels](roundoff/) the exact pressure of the stored binary64 input is positive. Computed HLL speeds coincide, giving NaN waves. Increasing the energy by one representable step restores consistency in all 36 directions.
- **Modal ordering.** The C face and point evaluators in [all 26 two-coordinate DG variants](faces/) return 1 and 2 for the same point and coefficients. This is a disagreement between two C interfaces.
- **Incomplete records.** The [two Maxwell diffusive flux rows][short] and the source speed list in three 2D MHD variants ([finite volume][fv], [P1][p1], [P2][p2]) each supply seven entries for eight fields. These omissions explain [the earlier Lean errors and unwritten C fields](../#what-failed).

## Controls and limits

The [structural check](structure.py) compares all **2,847 component updates** with [SSP-RK3](https://gkeyll.readthedocs.io/en/latest/dev/ssp-rk.html#ssp-rk3), including source updates. All agree. The [GR Maxwell derivative mix-up](../stages/) did not recur. The [volume sweep](volumes/) checks every returned component and mode on 600 deterministic samples across the 50 DG implementations. Only the P1 Vlasov output described above exceeded the absolute tolerance of $10^{-12}$.

The [reader](source.py) expands literal Racket data, quoted expressions and local bindings from pinned Git objects. It skips the modal blocks in Euler, MHD and Maxwell, some of which contain procedural generators. Their [C face](faces/) and [volume](volumes/) tests exercise the generated code directly. The volume comparison uses each implementation’s own physical flux and holds coordinates fixed. A match cannot certify the underlying PDE, all input values, floating-point equivalence, convergence or full simulations.

## Earlier reports

The [main README](../../README.md#which-counterexamples-were-already-reported) separates findings with no earlier public report located, different examples of known problems and direct reproductions. The December HLL tests revisit several problems first reported in Lax–Friedrichs solvers.

- **demirelo** documented the [scalar](https://github.com/lanyonai/AdvectionDiffusion/issues/2) and [Maxwell](https://github.com/lanyonai/MaxwellEquations/issues/1) hyperbolicity templates in July. **jsmorph** documented related [Euler](https://github.com/lanyonai/CompressibleEuler/issues/4), [MHD](https://github.com/lanyonai/IdealMHD/issues/3) and [Burgers](https://github.com/lanyonai/BurgersEquation/issues/3) checks.
- **jasisz** reported the [Maxwell cleaning speeds](https://github.com/lanyonai/MaxwellEquations/issues/2), [stationary MHD mode](https://github.com/lanyonai/IdealMHD/issues/1), [MHD cleaning speeds](https://github.com/lanyonai/IdealMHD/issues/2), [defective Jacobian](https://github.com/lanyonai/IdealMHD/issues/4), [DG ordering](https://github.com/lanyonai/AdvectionDiffusion/issues/7) and [Euler cancellation](https://github.com/lanyonai/CompressibleEuler/issues/2).
- **jasisz** showed [positive-pressure cells producing a negative-pressure face](https://github.com/lanyonai/CompressibleEuler/issues/3#issuecomment-5333142299) in Euler and [direct admission of negative pressure](https://github.com/lanyonai/IdealMHD/issues/1) in MHD. **jsmorph** explained the [Euler pressure requirement](https://github.com/lanyonai/CompressibleEuler/issues/4). **thinkthoughts** gave a [Lean counterexample](https://github.com/lanyonai/CompressibleEuler/issues/5).
- **jsmorph** reported the [indefinite viscosity tensor](https://github.com/lanyonai/BurgersEquation/issues/4). **demirelo’s Courant Kernel** also tested [both scalar families](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/benchmarks/lanyon/diffusion_audit/README.md#validation-and-controls).
- **ilerik** reported the [advection zero-speed division](https://github.com/lanyonai/AdvectionDiffusion/issues/4). **jasisz** reported [Burgers](https://github.com/lanyonai/AdvectionDiffusion/issues/4#issuecomment-5334195906) and [Vlasov](https://github.com/lanyonai/ElectrostaticVlasov/issues/1) in August. **jsmorph** filed the [standalone Burgers issue](https://github.com/lanyonai/BurgersEquation/issues/2) in September.

## Reproduction

Run from the repository root with Python 3.9+, Git and a C11 compiler. The driver fetches the six pinned revisions into temporary directories, reads Git objects directly, and compiles and runs the published C with test drivers.

```sh
python3 audit/specs/run.py
```

After [setting up Lean and Mathlib](../../README.md#reproduce-the-challenge), include the formal checks with

```sh
lake env python3 audit/specs/run.py --lean
```

Use `--clones DIR` to read existing clones under `DIR/<repository>`. Use `--group` with `scalars`, `fluids`, `vlasov`, `maxwell` or `shared` to run one group. The shared group covers record lengths, time steps, modal ordering, volume quadrature, zero-speed waves and rounding. A successful run means the expected discrepancies and controls were reproduced. The Lean runs use the [same axiom checks](../check.py) as the original replay.

[a]: https://github.com/lanyonai/AdvectionDiffusion/tree/2937d566129f45999b9faeec6b37675be81cab19/specifications
[b]: https://github.com/lanyonai/BurgersEquation/tree/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications
[e]: https://github.com/lanyonai/CompressibleEuler/tree/baea23e8c0e076bf40f709b1842ee8a7b9819177/specifications
[v]: https://github.com/lanyonai/ElectrostaticVlasov/tree/e19cbec65ea8ff4545a80bd27687323fc5ca3449/specifications
[m]: https://github.com/lanyonai/IdealMHD/tree/894591c153dc506f7e852836cac6acc8af13c9c7/specifications
[x]: https://github.com/lanyonai/MaxwellEquations/tree/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications
[short]: https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/specifications/hyperbolic_maxwell_2d.rkt#L46-L48
[fv]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_2d.rkt#L72
[p1]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_2d_dg_p1.rkt#L72
[p2]: https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/specifications/ideal_mhd_2d_dg_p2.rkt#L72
