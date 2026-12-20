# Replay of Lanyon’s public Lean sources

**Lean rejected two proof scripts for constant-state volume identities in the December 19, 2026 GR Maxwell release.** [Six Lean proofs](../Challenge.lean) refute the x and y statements in that file. Four other files fail because their definitions omit required fields.

The December 20, 2026 [replay](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427) covered **106 files, 3,644 theorem declarations and 212 lemmas**. Of those files, 101 checked in full and five failed. Counts include repeated declarations in different files. The audit used the public default branches at the [pinned commits](revisions.json). The other two public repositories, [LanyonScripts](https://github.com/lanyonai/LanyonScripts/tree/850d032210ff74bacbe4ae7296b672887f48dff0) and [gkeyll](https://github.com/lanyonai/gkeyll/tree/5f1935680e89210e7d099ede2fe15bbdc873e682), contained no Lean files. The audit does not cover historical revisions, private source, Rocq or Lanyon’s internal prover.

| Pinned repository | Lean files | Theorems | Lemmas | Files passing | Replay log |
|---|---:|---:|---:|---:|---|
| [AdvectionDiffusion](https://github.com/lanyonai/AdvectionDiffusion/tree/2937d566129f45999b9faeec6b37675be81cab19) | 21 | 738 | 42 | 21 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060830) |
| [BurgersEquation](https://github.com/lanyonai/BurgersEquation/tree/29e92197581c02b27ba64d822cf69cf1be8d0062) | 21 | 738 | 42 | 21 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395061014) |
| [CompressibleEuler](https://github.com/lanyonai/CompressibleEuler/tree/baea23e8c0e076bf40f709b1842ee8a7b9819177) | 14 | 428 | 28 | 14 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060806) |
| [ElectrostaticVlasov](https://github.com/lanyonai/ElectrostaticVlasov/tree/e19cbec65ea8ff4545a80bd27687323fc5ca3449) | 8 | 456 | 16 | 8 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395061009) |
| [GeneralRelativisticMaxwell](https://github.com/lanyonai/GeneralRelativisticMaxwell/tree/10b264433d1c34bd6947af270109a79491fb772c) | 14 | 428 | 28 | 13 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060611) |
| [IdealMHD](https://github.com/lanyonai/IdealMHD/tree/894591c153dc506f7e852836cac6acc8af13c9c7) | 14 | 428 | 28 | 11 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060828) |
| [MaxwellEquations](https://github.com/lanyonai/MaxwellEquations/tree/37061ddff1b29c86d9d87bd2c04fb6f7697c1091) | 14 | 428 | 28 | 13 | [Job](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50683770427/job/156395060924) |
| **Total** | **106** | **3,644** | **212** | **101** | |

[Per-file results](results.jsonl) · [Lean diagnostics](diagnostics.txt) · [Checker](check.py) · [Separate tests on modified copies](https://github.com/Deicyde/Lanyon-Audit/actions/runs/50684597639)

## What the passing statements guarantee

[The follow-up audit](substance/) classifies each of the 3,634 passing theorem declarations and links it to the pinned source. It includes a [December reproduction](spectrum/) of the [August flux and speed discrepancy reported by jasisz](https://github.com/lanyonai/GeneralRelativisticMaxwell/issues/1) and checks of [seven stage functions that use the wrong derivative](stages/). The [six-repository specification audit](specs/) tests the other 92 Racket files and corresponding C routines.

## What Lean reported

Lean returned an axiom report for all 3,856 declarations. **3,634 theorem declarations and all 212 lemmas** used only standard axioms or none. The other ten theorem declarations depended on Lean’s error-recovery placeholder `sorryAx`.

| Reason | Affected theorem declarations | Evidence |
|---|---:|---|
| False equalities in GR Maxwell | 2 | Lean checked both negations. |
| Incomplete diffusive flux records in ordinary Maxwell | 2 | The x and y definitions both lack `diffusive_flux_psi`. |
| Incomplete source records in IdealMHD | 6 | Two declarations per file depend on definitions missing `mu8` or `lambda8`. |

The last eight declarations depend on incomplete definitions. This audit found no mathematical counterexample to those eight statements.

## What failed

### GeneralRelativisticMaxwell

[The x and y statements](https://github.com/lanyonai/GeneralRelativisticMaxwell/blob/10b264433d1c34bd6947af270109a79491fb772c/proofs/gr_hyperbolic_maxwell_2d_dg_p2.lean#L7374-L7670) each assert twelve equalities. The x proof leaves the Dz, By and phi equalities open. The y proof leaves Bx, Bz and psi open. [Three concrete inputs](../CHALLENGE.md#six-failed-equalities) turn the six equations into contradictions. [Challenge.lean](../Challenge.lean) proves each full negation three ways over the reals. After removing only those two declarations and their proofs in a temporary copy, the other 34 theorems and two lemmas check.

### MaxwellEquations

[`hyperbolic_maxwell_2d.lean`](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_2d.lean#L640-L648) requires an eighth field named `diffusive_flux_psi`. Both the [x constructor](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_2d.lean#L685-L693) and the [y constructor](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_2d.lean#L726-L734) omit it. The [two diffusive flux consistency statements](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/proofs/hyperbolic_maxwell_2d.lean#L742-L828) require that field to be zero for a zero gradient. Lean cannot construct the records as written. With just those two zero assignments inserted in a temporary copy, all 34 theorems and two lemmas check.

The [x](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/implementations/hyperbolic_maxwell_2d.c#L318-L325) and [y](https://github.com/lanyonai/MaxwellEquations/blob/37061ddff1b29c86d9d87bd2c04fb6f7697c1091/implementations/hyperbolic_maxwell_2d.c#L363-L370) C routines also omit the final write. The [test](psi_test.c) initializes two output buffers to known values and calls the routines with zero gradients. Both routines zero `phi`, but `psi` retains its previous value, 7 or −11. This test reads initialized storage throughout.

### IdealMHD

Three files share the same omissions in their source speed and source Jacobian eigenvalue definitions.

- [Finite volume](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d.lean#L996-L1027) and its [eigenvalue definition](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d.lean#L1143-L1174)
- [DG degree one](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d_dg_p1.lean#L996-L1027) and its [eigenvalue definition](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d_dg_p1.lean#L1143-L1174)
- [DG degree two](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d_dg_p2.lean#L996-L1027) and its [eigenvalue definition](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d_dg_p2.lean#L1143-L1174)

The records require eight entries, but the constructors supply only seven. The [`SourceHyperbolicity` and `SourceStability` statements](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/proofs/ideal_mhd_2d.lean#L1176-L1205) themselves stop at entry seven. Inserting `mu8 := 0` and `lambda8 := 0` in temporary copies lets the files check. This experiment says nothing about a bound for the eighth entry.

The matching [source speed routine](https://github.com/lanyonai/IdealMHD/blob/894591c153dc506f7e852836cac6acc8af13c9c7/implementations/ideal_mhd_2d.c#L455-L490) leaves `mu8` unwritten in all three C variants. [The C test](mhd_test.c) initializes `mu7` and `mu8` to 7 and 11. It observes 0 and 11 after each call. No result here depends on reading uninitialized memory.

## How to read the results

[The checker](check.py) fetches Git objects by commit, enumerates every `.lean` path and runs a separate Lean process per file. It keeps the complete input bytes and appends a `#print axioms` query for every theorem and lemma after the original source. It uses Lean 4.37.0-rc2 and [Mathlib `f5b7d33`](https://github.com/leanprover-community/mathlib4/tree/f5b7d335d253ead4ba240b0748f9eb3c2f4855a3), with a larger stack and recursion limit. The releases did not pin a Lean environment.

A passing file returns zero, answers every axiom query and uses only a subset of `propext`, `Classical.choice` and `Quot.sound`. In [the results](results.jsonl), `exit` is Lean’s exit code, `missing` lists unanswered queries and `extra` lists dependencies outside that set. `sorryAx` in a failed file can arise when Lean inserts placeholders to continue after errors. There are no explicit `sorry` commands in the 106 sources. A green replay job means it **completed the measurements**. Inspect the per-file outcomes for proof failures.

A passing proof establishes only the statement as written. For example, the [Vlasov velocity volume theorem](https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L1391-L1405) zeros all higher input modes and checks output mode 2. It cannot settle the behavior of [mixed mode 3](https://github.com/lanyonai/ElectrostaticVlasov/blob/e19cbec65ea8ff4545a80bd27687323fc5ca3449/proofs/es_vlasov_1x1v_dg_p1.lean#L1313-L1325). This replay does not establish numerical correctness of whole solvers.

## Reproduce the audit

From the repository root, use Elan, Python 3.9+, Git and a C11 compiler. The two workers can be reduced to one with `--jobs 1`. Network access is needed for dependencies and the pinned repositories. To reuse local Git clones, append `--clones /path/to/parent` to either script that fetches sources.

```sh
MATHLIB_NO_CACHE_ON_UPDATE=1 lake update
lake exe cache get $(awk '/^import Mathlib/ {print $2}' LanyonStatement.lean)
lake env python3 audit/check.py > /tmp/lanyon-replay.log
python3 audit/compare.py /tmp/lanyon-replay.log
```

[The comparison](compare.py) checks that every file’s record matches the archived replay, including the failures. The following commands run the independent negations and the separate diagnostic experiments.

```sh
python3 check_source.py
lake build Challenge
lake env python3 audit/diagnose.py
```

[The diagnostic script](diagnose.py) uses temporary copies. It never changes a pinned source file or supplies a replacement proof. It fills the two missing assignments in each incomplete file with zeros to isolate the build errors. The per-file results above always refer to the originals.
