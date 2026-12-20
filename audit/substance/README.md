# What Lanyon’s passing Lean theorems establish

**This is our classification of the 3,634 passing theorem declarations.** Two patterns can be checked mechanically. In 299 statements a real expression witnesses its own existence. Another 299 compare two copies of the same formula. Together these account for **598 declarations (16.5%)**.

For the rest, we classify 262 as direct consequences of definitions and 2,774 (76.3%) as checks of mathematical relationships. **The split between 2,178 restricted cases and 596 general local identities is a judgment about the allowed inputs.** These percentages describe statements, with repeated variants counted separately. They do not measure the fraction of a solver verified.

We consider the strongest results to be **196 local conservation identities**. None of the statements proves correctness of a complete simulation, convergence to a PDE solution, or equivalence between the Lean real-number formulas and floating-point C execution.

[Seven-repository verification run](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50685928808) · [Per-theorem indexes](#per-theorem-indexes) · [Reproduction](#reproduction) · [Original replay](../)

## How to interpret the counts

| What the statement establishes | Count | Share | Test used |
|---|---:|---:|---|
| Type alone supplies the answer | 299 | 8.2% | An existing real expression serves as its own existential witness. |
| Two copies of the same formula agree | 299 | 8.2% | After unfolding, each claimed bound is the order relation applied to the same value on both sides. |
| Direct consequence of the definition | 262 | 7.2% | A preset zero, a factor of zero in every term, or the same face formula on both sides. |
| Restricted correctness property | 2,178 | 59.9% | Equal states, zero gradients, a single shared slope, zero time step, zero right-hand side, or constant modal input. |
| More general local identity | 596 | 16.4% | Independent states or stencils. Conservation additionally requires distinct wave speeds. |
| **Total** | **3,634** | **100%** | One classification per theorem declaration, including multi-part statements. |

These are judgments about the content of a statement. A short proof can establish a useful invariant. In particular, a definition that returns the prescribed value can be a legitimate specification check. For that reason the 262 direct checks are separate from the 598 type-only claims and self-comparisons. Counting all three groups together gives **860 (23.7%)**.

In the strict sense of an implication that holds because its premise is impossible, **zero cases were found**. The only explicit solver preconditions in the passing theorem templates are the 196 nonzero speed gaps. Lean checked a concrete input for each with speeds −1 and +1 and unequal physical fluxes. This rules out an impossible premise even when the states must produce a nonzero flux jump.

## Two mistakes the passing theorems miss

### The flux and speed table can disagree

**Prior reports.** In [AdvectionDiffusion #2](https://github.com/lanyonai/AdvectionDiffusion/issues/2) on July 19 and [MaxwellEquations #1](https://github.com/lanyonai/MaxwellEquations/issues/1) on July 20, 2026, demirelo showed that the generated hyperbolicity statements supply no link between a listed value and a flux Jacobian. Later examples include [Euler](https://github.com/lanyonai/CompressibleEuler/issues/4), [MHD](https://github.com/lanyonai/IdealMHD/issues/3) and [Burgers](https://github.com/lanyonai/BurgersEquation/issues/3) from jsmorph. The counts here apply to the December releases.

The [hyperbolicity theorem](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L116-L118) has the shape `∃ r : Real, r = e`, repeated for each listed entry. Any real expression works, even a wrong one. The [stability theorem](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L120-L122) compares a [speed](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L56-L63) with a separately named [eigenvalue](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L102-L109). In this example both are just `a`. In all 299 passing pairs, the complete defining bodies match after ignoring whitespace and renaming the output fields.

For a hyperbolic system, the relevant mathematical question concerns the [eigenvalues and eigenvectors of the actual flux Jacobian](https://www.clawpack.org/riemann_book/html/Introduction.html). The two theorem families never establish that connection.

The [GR Maxwell mismatch reported by jasisz](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1) persists in our [December reproduction](../spectrum/). At an input accepted by Lanyon’s validators, Lean checked a nonzero vector with **Jv = v/2**, while both published lists have maximum magnitude **1/4**. The C solver reports HLL endpoints of **−1/4 and +1/4**. The original theorems still pass. This establishes an inconsistency. It leaves open which formula should change.

### Zero-step and zero-derivative tests hide a wrong component

In seven 2D and 3D GR Maxwell stage functions, the second Runge–Kutta stage uses the derivative of **Dz** in the update for **Dy**. The same choice appears in the Racket specification, Lean and C. The 14 corresponding theorems pass because each sets either the time step or every derivative to zero.

[The nonzero-input test](../stages/) gives **Dy = 1/4** where the componentwise update gives **0**. Lean verified the disagreement in all seven functions and C reproduced it. These examples expose gaps in what the theorems cover. The [two false volume statements](../../CHALLENGE.md#exact-theorems-published-by-lanyon) are a separate finding and are excluded from this count.

## Which checks carry mathematical content?

### General local identities · 596

| Passing declarations | Count | What is proved | What remains open |
|---|---:|---|---|
| [Flux conservation](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L379-L447) | 196 | For distinct wave speeds, the two fluctuations sum to the physical flux jump, component by component. | Whether these speeds bound the actual spectrum, how a zero gap is handled, and whether the full discretization converges. |
| [Wave jump](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L263-L303) | 196 | Two waves sum to the right state minus the left state. | Equal and opposite errors in the waves can cancel. |
| [Finite-volume reconstruction symmetry](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_1d.lean#L548-L554) | 108 | Reversing the neighboring cells exchanges left and right reconstruction. | Accuracy and monotonicity of the reconstructed solution. |
| [Interface state symmetry](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_1d.lean#L699-L725) | 48 | The interface average is unchanged by swapping the two sides. | Whether it gives an accurate physical interface value. |
| [Interface gradient antisymmetry](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_1d.lean#L732-L753) | 48 | Reversing the paired values at fixed coordinates reverses the gradient. | Accuracy of the gradient and behavior in floating-point arithmetic at degenerate spacings. |

The first row is especially useful because it connects separate formulas for the physical flux and the wave solver. Here “general” describes how freely the inputs vary. The category makes no judgment about proof difficulty or novelty.

### Restricted checks · 2,178

| Inputs and property | Count | Interpretation |
|---|---:|---|
| [Zero time step or zero supplied right-hand side](../stages/) | 604 | 302 of each. All stage states are set equal. These check preservation of the supplied state. |
| [Identical states and coordinates give zero waves](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L257-L262) | 196 | A consistency property on equal inputs. |
| [Zero fluctuations on the same inputs](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L331-L372) | 392 | Left and right outputs are weighted sums of the zero waves. These are corollaries of the preceding checks. |
| [Three-cell reconstruction](https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/proofs/compressible_euler_1d.lean#L791-L855) | 432 | 216 constant stencils and 216 affine stencils. A single slope is shared by all state components. |
| [Modal face reconstruction](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_2d_dg_p2.lean#L967-L1068) | 324 | 176 constant states and 148 single-slope checks beyond the 28 direct identities. Mixed and higher modes are zero in the tested inputs. |
| [Volume term compared with a separate flux](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L588-L599) | 86 | Despite “LinearityPreservation” in the name, the input is constant. One output mode is compared with twice the flux in 28 cases or four times the flux in 58. This check caught the two excluded GR failures. |
| [Diffusion with zero gradient](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_1d.lean#L135-L164) | 48 | The underlying formula uses a gradient and must vanish at zero. |
| [Equal interface inputs or paired equal gradient inputs](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_1d.lean#L717-L753) | 96 | 48 state and 48 gradient checks. |

### Direct checks · 262

- **146** [diffusion formulas](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L133-L154) return literal zero regardless of the gradient.
- **88** volume checks ask whether mode zero is zero. In [86 cases the answer is hard-coded](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L562-L586). In [two others every summand has a zero factor](https://github.com/lanyonai/CompressibleEuler/blob/baea23e8c0e076bf40f709b1842ee8a7b9819177/proofs/compressible_euler_2d_dg_p2.lean#L2466-L2469).
- **28** one-dimensional degree-one face checks substitute a constant and slope into [the formula for the face](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L483-L501) and assert [that same sum or difference](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L535-L553).

## Per-theorem indexes

Each row links to the exact declaration at the pinned commit. The counts include repeated declarations across solver variants. For perspective, the 3,634 rows contain 2,472 distinct pairs of repository and fully qualified name. Names alone cannot determine mathematical equivalence.

| Repository and index | Type only | Self-comparison | Direct | Restricted | General | Total |
|---|---:|---:|---:|---:|---:|---:|
| [AdvectionDiffusion](AdvectionDiffusion.tsv) | 57 | 57 | 36 | 450 | 138 | 738 |
| [BurgersEquation](BurgersEquation.tsv) | 57 | 57 | 36 | 450 | 138 | 738 |
| [CompressibleEuler](CompressibleEuler.tsv) | 38 | 38 | 40 | 252 | 60 | 428 |
| [ElectrostaticVlasov](ElectrostaticVlasov.tsv) | 36 | 36 | 32 | 272 | 80 | 456 |
| [GeneralRelativisticMaxwell](GeneralRelativisticMaxwell.tsv) | 38 | 38 | 40 | 250 | 60 | 426 |
| [IdealMHD](IdealMHD.tsv) | 35 | 35 | 40 | 252 | 60 | 422 |
| [MaxwellEquations](MaxwellEquations.tsv) | 38 | 38 | 38 | 252 | 60 | 426 |
| **Total** | **299** | **299** | **262** | **2,178** | **596** | **3,634** |

## The 212 helper lemmas

The [two algebraic lemmas](https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/linear_advection_1d_dg_p1.lean#L409-L420) appear once each in all 106 files. Their statements and proofs match across files after whitespace removal. `two_wave_flux_jump` derives the weighted flux identity from two specified wave formulas and a nonzero gap. `Rinv_sym_gap` rewrites the inverse of the gap between opposite speeds. These useful algebraic steps are counted separately from the solver theorems.

## Reproduction

[The scanner](scan.py) reads Git objects from the [same commits](../revisions.json) as the [original Lean replay](../results.jsonl). It counts `theorem` declarations with standard axiom dependencies, including unaffected declarations in files with other failures. It excludes ten declarations with `sorryAx` and all 212 helper lemmas. It classifies entire conjunctions by the input restrictions and the quantities compared. The rules target this fixed set of generated files. They are not a general test for mathematical significance.

[The Lean generator](proofs.py) discards every upstream proof and retains the necessary source definitions. It checks all 299 existential claims with the supplied value and reflexivity, all 299 comparisons with `le_refl`, 260 direct checks with `rfl`, and two zero-product sums by simplification. It also checks all 196 conservation witnesses against the speed functions and a component of the physical flux. The scanner matches the nonzero-gap hypothesis to those speed functions. The [CI run](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50685928808) verifies every generated declaration’s axiom dependencies.

After [setting up Lean and Mathlib](../../CHALLENGE.md#reproduce-the-challenge), run from the repository root

```sh
python3 audit/substance/scan.py
lake env python3 audit/substance/proofs.py
lake env python3 audit/spectrum/check_spectrum.py
lake env python3 audit/stages/check_stages.py
```

Use `--clones DIR` to reuse existing pinned Git clones. With `--repo IdealMHD` the first two commands check one repository. Use `--emit DIR` on the second command to inspect the generated Lean files without running them. The first command compares all rows against the checked-in indexes by default. Use `--write` to regenerate them.
