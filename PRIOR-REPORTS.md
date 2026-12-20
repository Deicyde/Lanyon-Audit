# Which counterexamples were already reported?

**Three of the four GR Maxwell findings have no earlier public report we could locate.** The flux and speed discrepancy was already documented, down to the numerical example.

We reviewed 25 issues and 15 comments across the [seven solver repositories](audit/revisions.json), checked linked reproductions and searched GitHub and the web through December 20, 2026. We count a problem as previously reported even if our input or proof differs. This search concerns Lanyon’s implementations and cannot establish priority.

## No earlier public report found

| Finding | What the audit establishes |
|---|---|
| [GR Maxwell x and y volume claims](README.md#two-published-claims-that-lean-rejects) | Lean rejects both published proofs. Three equalities in each original statement fail on concrete inputs. [Burgers #5](https://github.com/lanyonai/BurgersEquation/issues/5) tested a deliberately modified formula in another solver. |
| [GR Maxwell Runge–Kutta update](audit/stages/) | Seven functions use `Dz1_rhs` to update `Dy`. The same input gives **1/4** instead of **0** in each. |
| [Vlasov two-state Jacobian](audit/specs/vlasov/#a-separate-limit-of-the-hyperbolicity-statement) | At $f=q=m=1$ and $E_x=0$, the augmented $(f,E_x)$ system has only one independent eigenvector. This caveat applies only when the field varies as a state coordinate. |

We also found no earlier report of two **missing-field errors** affecting four files. [Maxwell](audit/#maxwellequations) omits `diffusive_flux_psi` and [three IdealMHD files](audit/#idealmhd) omit the eighth source speed and eigenvalue. The corresponding C routines leave fields unwritten. The eight affected theorem declarations depend on incomplete definitions.

## Different examples of known problems

| Case in this audit | Earlier report | What differs |
|---|---|---|
| [Vlasov P1 mixed volume term](audit/specs/vlasov/) | [jasisz, AdvectionDiffusion #7](https://github.com/lanyonai/AdvectionDiffusion/issues/7) found a mixed term using the wrong coordinate in advection. | We found the same pattern in Vlasov. The velocity integral gives **4/3**, while the released formula returns **0**. |
| [Euler and MHD roundoff](audit/specs/roundoff/) | [jasisz, Euler #2](https://github.com/lanyonai/CompressibleEuler/issues/2) showed internal energy rounding **negative** in the older Lax–Friedrichs solver. | With total energy stored as binary64 `0.1`, internal energy rounds to **zero**. The two HLL speeds coincide and C returns NaN waves in 21 variants. |

We found no earlier public report of these two specific cases.

## Previously reported and reproduced

| Finding | Earlier public evidence | What this audit adds |
|---|---|---|
| [GR Maxwell flux and speed table](audit/spectrum/) | [jasisz, August 18](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1) identified the same block. [demirelo, December 15](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/docs/GR-FLUX-CHECK.md) checked **1/2 versus 1/4** in 3D. | Lean checks all 12 rows of the published 1D Jacobian. The C test includes the December HLL bounds. |
| [Maxwell](audit/specs/maxwell/) and [MHD](audit/specs/fluids/#hll-misses-both-cleaning-waves) cleaning waves | jasisz showed the earlier Lax–Friedrichs bounds miss waves in [Maxwell #2](https://github.com/lanyonai/MaxwellEquations/issues/2) and [IdealMHD #2](https://github.com/lanyonai/IdealMHD/issues/2). | The December HLL intervals exclude **4** in Maxwell and **±1** in MHD. |
| [Ordinary MHD stationary mode](audit/specs/fluids/#the-ordinary-mhd-table-omits-a-stationary-mode) | [jasisz, IdealMHD #1](https://github.com/lanyonai/IdealMHD/issues/1) identified the missing zero eigenvalue in the full eight-state system. | The HLL interval **[1, 3]** also excludes zero in all seven ordinary variants. |
| [MHD lacks an eigenbasis](audit/specs/fluids/#a-cleaning-model-without-a-complete-eigenbasis) | [jasisz, IdealMHD #4](https://github.com/lanyonai/IdealMHD/issues/4) gave the same positive-pressure state and a Jordan chain. | Lean verifies a Jordan chain at that state. We also find a separate example at zero cleaning speed. |
| [Positive cell pressures yield negative face pressure](audit/specs/fluids/#positive-pressure-cells-produce-a-negative-pressure-face) | [jasisz’s August 18 comment on Euler #3](https://github.com/lanyonai/CompressibleEuler/issues/3#issuecomment-5333142299) gave a three-cell Euler example. | A simpler rational example gives **−1/2** in three Euler and six MHD variants. Lean checks the Euler example. |
| [Validators accept negative pressure](audit/specs/fluids/#validators-accept-negative-pressure-directly) | [jsmorph, Euler #4](https://github.com/lanyonai/CompressibleEuler/issues/4) explained the gap. [thinkthoughts, Euler #5](https://github.com/lanyonai/CompressibleEuler/issues/5) proved a concrete case. [jasisz, IdealMHD #1](https://github.com/lanyonai/IdealMHD/issues/1) gave an MHD example. | We test the direct input separately from reconstruction in 21 energy-based variants. |
| [Indefinite diffusion tensor](audit/specs/scalars/) | [jsmorph, Burgers #4](https://github.com/lanyonai/BurgersEquation/issues/4) gave the same matrix and gradient. [Courant Kernel](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/benchmarks/lanyon/diffusion_audit/README.md#validation-and-controls) also tested both solver families. | We check the negative direction in four variants of each solver. |
| [Zero-speed division](audit/specs/zero/) | [ilerik, advection](https://github.com/lanyonai/AdvectionDiffusion/issues/4), jasisz on [Burgers](https://github.com/lanyonai/AdvectionDiffusion/issues/4#issuecomment-5334195906) and [Vlasov](https://github.com/lanyonai/ElectrostaticVlasov/issues/1), and [jsmorph, Burgers #2](https://github.com/lanyonai/BurgersEquation/issues/2). | C returns NaN in 100 directions, including the [72 scalar directions tested by Courant Kernel](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/benchmarks/lanyon/lf_audit/README.md). All 100 unit-speed controls pass. |
| [DG face and point evaluators disagree](audit/specs/faces/) | [jasisz, AdvectionDiffusion #7](https://github.com/lanyonai/AdvectionDiffusion/issues/7) reported the coordinate swap in advection and Burgers. | We reproduce it in 26 variants across all six non-GR repositories. |

In July, demirelo documented the [limits of the hyperbolicity proofs](audit/specs/#earlier-reports). The [classification of 3,634 passing claims](audit/substance/) is our own assessment.

[Back to the audit](README.md) · [Reproduce the GR findings](CHALLENGE.md) · [Other six repositories](audit/specs/)
