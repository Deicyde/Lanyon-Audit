# A diffusion tensor with a backward direction

In **eight specifications**, Lanyon requires positive diagonal entries for a full diffusion or viscosity tensor. Those conditions allow an indefinite matrix, even a symmetric one. This matters because [Lanyon’s energy-decay argument](https://lanyon.ai/research/advection-diffusion/) assumes a positive semidefinite tensor for incompressible transport.

| Model | 2D finite volume | 2D DG degree 1 | 2D DG degree 2 | 3D finite volume |
|---|---|---|---|---|
| Advection–diffusion | [Racket][a2] | [Racket][a21] | [Racket][a22] | [Racket][a3] |
| Viscous Burgers | [Racket][b2] | [Racket][b21] | [Racket][b22] | [Racket][b3] |

[jsmorph reported this matrix and gradient in BurgersEquation #4](https://github.com/lanyonai/BurgersEquation/issues/4) on September 9, 2026. [Courant Kernel](https://github.com/demirelo/courant-kernel/blob/63d23367f086455b9ef071a68e42be3259a65140/benchmarks/lanyon/diffusion_audit/README.md#validation-and-controls) also recorded eight accepted indefinite tensors across both repositories. Here we check the negative direction with jsmorph’s example in all eight December variants.

## Counterexample

Take the matrix and gradient below, extending the matrix with a unit third diagonal and zeros elsewhere in 3D. The third gradient component is then zero.

```text
D = [1  2]      g = [ 1]      Dg = [−1]      gᵀDg = −2
    [2  1]          [−1]           [ 1]
```

The C parameter validators for [advection–diffusion][ca] and [Burgers][cb] accept this matrix. All eight implementations return the same negative quadratic form. Changing the gradient to $(1,1)$ gives $+6$ as a control.

On a periodic domain, integration by parts gives the diffusion contribution to $d(\|f\|_2^2/2)/dt$ as $-\int (\nabla f)^T D \nabla f$. For $f=\sin(x-y)$, this contribution is **positive**. In fact $\nabla\cdot(D\nabla f)=2f$. This example also works for Lanyon’s scalar Burgers equation because the two advective flux derivatives cancel for this profile.

This is a **gap in the input conditions**. The flux routines correctly compute the supplied matrix times the gradient. The example refutes the implication from accepted parameters to dissipative diffusion. It leaves Lanyon’s conditional energy argument intact. Its [advection][la] and [Burgers][lb] Lean consistency theorems test the zero gradient, which always produces zero for any matrix.

## Reproduce

From the audit repository root with the two [pinned commits](../../revisions.json) available in `DIR/AdvectionDiffusion` and `DIR/BurgersEquation`, run

```sh
lake env python3 audit/specs/scalars/check.py --clones DIR --lean
```

Omit `lake env` and `--lean` for the Python and C checks alone. The [runner](check.py) reads the Racket data from Git, checks the parameter inequalities and exercises all eight C validators and pairs of flux functions. The Lean check extracts the original types, diffusive fluxes and consistency theorems. The eight files share four distinct sets of these definitions. The runner compares the duplicates and checks one exact counterexample per set, alongside all ten distinct zero-gradient checks.

### Other checks across the 42 scalar specifications

The runner compares the scalar flux, its characteristic speed, the diffusive flux and the two Lax–Friedrichs wave identities against independent calculations on four pairs of states with nonzero speed bounds per direction. It also tests minmod reconstruction on three stencils, affine gradients in the centered schemes and each DG basis mode separately at both faces. In the 24 DG files it compares all volume outputs for two mixed states to tensor-product Gauss quadrature with absolute tolerance $10^{-12}$. These are sampled checks of the specified formulas. Agreement with the chosen quadrature does not imply exact integration of every nonlinear polynomial, convergence, or stability of a full simulation.

### Earlier reports and the December revisions

- [AdvectionDiffusion #7](https://github.com/lanyonai/AdvectionDiffusion/issues/7) by jasisz describes a C reference evaluator that swaps modal coordinates, plus earlier volume discrepancies. The face tests here use the Racket reconstruction convention. A separate spot check of the December Racket and C volume formulas gave the expected $14/15$ for the reported degree-one advection case and $4$ for the degree-two advection and Burgers cases, within $10^{-12}$. The older volume discrepancies did not recur on those inputs.
- [BurgersEquation #5](https://github.com/lanyonai/BurgersEquation/issues/5) by jsmorph shows how an incorrect replacement for a volume mode can evade the proofs. The [December theorems](https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/proofs/inviscid_burgers_1d_dg_p2.lean#L598-L618) still constrain only modes 0 and 1 on constant data. Our runner compares all output modes on mixed inputs. It does not repeat the mutation experiment.
- The wave tests here use nonzero bounds. Earlier reports cover zero denominators in [advection](https://github.com/lanyonai/AdvectionDiffusion/issues/4) and [Burgers](https://github.com/lanyonai/BurgersEquation/issues/2). The checks of the Racket expressions here also leave open the floating-point cancellation and compiler effects discussed in [AdvectionDiffusion #5](https://github.com/lanyonai/AdvectionDiffusion/issues/5) and [#6](https://github.com/lanyonai/AdvectionDiffusion/issues/6).

[a2]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/advection_diffusion_full_2d.rkt#L9-L21
[a21]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/advection_diffusion_full_2d_dg_p1.rkt#L9-L21
[a22]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/advection_diffusion_full_2d_dg_p2.rkt#L9-L21
[a3]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/specifications/advection_diffusion_full_3d.rkt#L9-L25
[ca]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/implementations/advection_diffusion_full_2d.c#L32-L43
[la]: https://github.com/lanyonai/AdvectionDiffusion/blob/2937d566129f45999b9faeec6b37675be81cab19/proofs/advection_diffusion_full_2d.lean#L284-L300
[b2]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications/viscous_burgers_full_2d.rkt#L9-L21
[b21]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications/viscous_burgers_full_2d_dg_p1.rkt#L9-L21
[b22]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications/viscous_burgers_full_2d_dg_p2.rkt#L9-L21
[b3]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/specifications/viscous_burgers_full_3d.rkt#L9-L25
[cb]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/implementations/viscous_burgers_full_2d.c#L30-L39
[lb]: https://github.com/lanyonai/BurgersEquation/blob/29e92197581c02b27ba64d822cf69cf1be8d0062/proofs/viscous_burgers_full_2d.lean#L262-L278
