"""Check scalar physical fluxes, speeds, LF waves, stencils and diffusion inputs."""
import argparse
from fractions import Fraction as Q
from itertools import product
import math
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))
from check import REVISIONS, check, git
sys.path.insert(0, str(HERE.parent))
from source import specs


def require(ok, context):
    if not ok:
        raise ValueError(context)


def value(expr, env):
    """Only the real arithmetic operations used by the scalar tests."""
    if isinstance(expr, str):
        return env[expr]
    if not isinstance(expr, list):
        return Q(str(expr))
    op, *terms = expr
    xs = [value(x, env) for x in terms]
    if op == "-":
        return -xs[0] if len(xs) == 1 else xs[0] - xs[1]
    if op == "/":
        return xs[0] / xs[1]
    if op == "sqrt":
        return math.sqrt(xs[0])
    if op == "abs":
        return abs(xs[0])
    return {"+": sum, "*": math.prod, "max": max, "min": min}[op](xs)


def traces(stem, reconstruction, dim):
    """Compare every modal coefficient separately with tensor Legendre traces."""
    if "_dg_" not in stem:
        for left, mid, right, slope in [(0, 2, 5, 2), (8, 4, 3, -1), (1, 2, 1, 0)]:
            env = dict(f_L=left, f=mid, f_R=right)
            for side, sign in [("left", -1), ("right", 1)]:
                for expr, in reconstruction[side + "-reconstruction"]:
                    require(value(expr, env) == mid + sign * Q(slope, 2), stem)
        return
    n = int(stem[-1]) + 1

    def legendre(i, x):
        return (1, x, (3*x*x - 1) * Q(1, 2))[i]

    for mode in range(n**dim):
        env = {f"f_{k}": int(k == mode) for k in range(n**dim)}
        for side, s in [("left", -1), ("right", 1)]:
            for i, (expr,) in enumerate(reconstruction[side + "-reconstruction"]):
                for t in (Q(-1, 2), Q(0), Q(1, 2)):
                    x, y = (s, t) if i == 0 else (t, s)
                    ref = legendre(mode % n, x) * legendre(mode // n, y)
                    require(value(expr, dict(env, xi=x, eta=y)) == ref, (stem, i, mode, t))


def centered(stem, block, axes):
    """Recover an affine field's gradient from a Cartesian stencil in each direction."""
    coeffs = dict(x=2, y=-3, z=5)
    env = {}
    for i in axes:
        for side, pos in [("L", -1), ("R", 1)]:
            tag = side + i
            env[i + "_" + tag] = pos
            env["f_" + tag] = 7 + pos * coeffs[i]
            for j in axes:
                if i == j:
                    continue
                for other, offset in [("L", -2), ("R", 2)]:
                    suffix = tag + "_" + other + j
                    env[j + "_" + suffix] = offset
                    env["f_" + suffix] = env["f_" + tag] + offset * coeffs[j]
    for i in range(len(axes)):
        require(value(block["interface-state"][i][0], env) == 7, stem)
        grad = [value(e, env) for e, in block["interface-gradients"][i]]
        require(grad == [coeffs[a] for a in axes], (stem, grad))


def volume(stem, dg, dim, speeds):
    """Independently form tensor-product Gauss sums of F(f) times ∂i(test)."""
    n = int(stem[-1]) + 1
    a = math.sqrt(1/3 if n == 2 else 3/5)
    rule = [(-a, 1), (a, 1)] if n == 2 else [(-a, 5/9), (0, 8/9), (a, 5/9)]
    modes = range(n**dim)

    def basis(k, point, derivative=None):
        def at(j, x):
            i = k // n**j % n
            if j == derivative:
                return (0, 1, 3*x)[i]
            return (1, x, (3*x*x-1)/2)[i]
        return math.prod(at(j, x) for j, x in enumerate(point))

    for seed in (1, 3):
        coeffs = [((seed * i + i*i + 2) % 11 - 5)/8 for i in modes]
        env = {f"f_{k}": c for k, c in enumerate(coeffs)}
        env.update(zip(["a"] if dim == 1 else ["ax", "ay"], speeds))
        for direction in range(dim):
            ref = [0.0] * len(modes)
            for nodes in product(rule, repeat=dim):
                point, weights = zip(*nodes)
                f = sum(c * basis(k, point) for k, c in enumerate(coeffs))
                flux = f*f/2 if "burgers" in stem else speeds[direction]*f
                for k in modes:
                    ref[k] += math.prod(weights) * flux * basis(k, point, direction)
            for k in modes:
                got = value(dg["volume-integrals"][direction][k][0], env)
                require(abs(got - ref[k]) < 1e-12, (stem, direction, k, got, ref[k]))


def test_scalar(stem, blocks):
    model, lf, reconstruction = blocks[:3]
    axes = model["coordinates"]
    dim = len(axes)
    require(axes == list("xyz"[:dim]) and model["state"] == ["f"], stem)
    burgers = "burgers" in stem
    full = "_full_" in stem
    tensor = "nu_" if burgers else "D"
    iso = "nu" if burgers else "D"
    velocities = ["a"] if dim == 1 else ["a" + a for a in axes]
    grad = [2, -3, 5][:dim]
    env = dict(zip(velocities, [-3, 2, -5]))
    env.update({"f_" + a: v for a, v in zip(axes, grad)})
    env[iso] = 3
    # Distinct off-diagonal entries make an accidental transpose visible.
    for i, a in enumerate(axes):
        for j, b in enumerate(axes):
            env[tensor + a + b] = 20 if i == j else 1 + i*dim + j
    if full or iso in model["parameters"]:
        centered(stem, blocks[-1], axes)
    traces(stem, reconstruction, dim)
    if "_dg_" in stem:
        volume(stem, reconstruction, dim, [env[v] for v in velocities])
    for i, a in enumerate(axes):
        speed = env[velocities[i]]
        flux = (lambda u: u*u*Q(1, 2)) if burgers else (lambda u: speed*u)
        if full:
            expected = sum(env[tensor + a + b] * g for b, g in zip(axes, grad))
        else:
            expected = env[iso] * grad[i] if iso in model["parameters"] else 0
        for left, right in [(-3, 1), (2, 5), (4, -6), (-2, -5)]:
            env.update(f=left, f_L=left, f_R=right)
            require(value(model["fluxes"][i][0], env) == flux(left), (stem, a, "flux"))
            derivative = left if burgers else speed
            require(value(model["wavespeeds"][i][0], env) == derivative, (stem, a, "speed"))
            require(value(model["diffusive-fluxes"][i][0], env) == expected, (stem, a, "diffusion"))
            bound = max(abs(left), abs(right)) if burgers else abs(speed)
            speeds = [value(e, env) for e in lf["speeds"][i]]
            waves = [value(e, env) for e, in lf["waves"][i]]
            require(speeds == [-bound, bound] and sum(waves) == right-left, (stem, a, "LF"))
            require(sum(w*s for w, s in zip(waves, speeds)) == flux(right)-flux(left), stem)


def counterexample(stem, model):
    axes = model["coordinates"]
    k = "nu_" if "burgers" in stem else "D"
    diag = [k+a+a for a in axes]
    require(model["state-assumptions"] == [] and
            model["parameters-assumptions"] == [[">", d, 0] for d in diag], stem)
    params = dict.fromkeys(model["parameters"], 0)
    params.update(dict.fromkeys(diag, 1))
    params[k+"xy"] = params[k+"yx"] = 2
    for gy in (-1, 1):
        g = [1, gy, 0][:len(axes)]
        env = dict(params, f=0, f_x=1, f_y=gy, f_z=0)
        flux = [value(e, env) for e, in model["diffusive-fluxes"]]
        require(sum(v*w for v, w in zip(g, flux)) == 2 + 4*gy, (stem, flux))
    return params, diag


def c_probe(work, source, name, params):
    (work / "upstream.c").write_bytes(source)
    fields = ", ".join(f".{key}={v}" for key, v in params.items())
    (work / "test.c").write_text(f"""
#define main upstream_main
#include "upstream.c"
#undef main
int main(void) {{
    {name}_parameters p = {{ {fields} }};
    {name}_coordinates c = {{0}};
    {name}_state u = {{0}};
    if (!{name}_parameters_valid(&p) || !{name}_state_valid(&u)) return 1;
    for (int y = -1; y <= 1; y += 2) {{
        {name}_gradient g = {{.f_x=1, .f_y=y}};
        {name}_diffusive_flux xflux = {{0}}, yflux = {{0}};
        {name}_x_diffusive_flux(&c, &p, &u, &g, &xflux);
        {name}_y_diffusive_flux(&c, &p, &u, &g, &yflux);
        if (xflux.diffusive_flux_f + y*yflux.diffusive_flux_f != 2 + 4*y) return 2;
    }}
    return 0;
}}
""")
    subprocess.run(["cc", "-std=c11", "-O2", work/"test.c", "-lm", "-o", work/"test"], check=True)
    subprocess.run([work/"test"], check=True)


def lean_probe(lean, name, params, diag):
    """Extract precisely the input types, flux definitions and zero-gradient checks."""
    types = lean[lean.index("namespace "):lean.index("structure Flux where")]
    diffusion = lean[lean.index("structure SpatialGradient where"):lean.index("structure Source where")]
    fields = ", ".join(f"{key} := {v}" for key, v in params.items())
    positive = " ∧ ".join(f"0 < p.{d}" for d in diag)
    origin = ", ".join(["0"] * len(diag))
    grad = "1, -1" if len(diag) == 2 else "1, -1, 0"
    return types + diffusion + f"""
theorem positiveDiagonalCounterexample :
    let p : Parameters := {{ {fields} }}
    let c : Coordinates := ⟨{origin}⟩
    let g : SpatialGradient := ⟨{grad}⟩
    let fx := (xDiffusiveFluxExprs c p ⟨0⟩ g).diffusive_flux_f
    let fy := (yDiffusiveFluxExprs c p ⟨0⟩ g).diffusive_flux_f
    {positive} ∧ g.f_x * fx + g.f_y * fy = -2 := by
  norm_num [xDiffusiveFluxExprs, yDiffusiveFluxExprs]

end {name}
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True)
    parser.add_argument("--lean", action="store_true")
    args = parser.parse_args()
    probes = {}
    header = None
    count = 0
    with tempfile.TemporaryDirectory() as tmp:
        for repo in ("AdvectionDiffusion", "BurgersEquation"):
            inputs = specs(repo, args.clones)
            require(len(inputs) == 21, repo)
            for stem, blocks in inputs.items():
                test_scalar(stem, blocks)
                if "_full_" not in stem or len(blocks[0]["coordinates"]) < 2:
                    continue
                params, diag = counterexample(stem, blocks[0])
                name = stem.split("_dg_")[0]
                read = lambda path: git(args.clones/repo, "show", f"{REVISIONS[repo]}:{path}")
                c_probe(Path(tmp), read(f"implementations/{stem}.c"), name, params)
                lean = read(f"proofs/{stem}.lean").decode()
                probe = lean_probe(lean, name, params, diag)
                require(probes.setdefault(name, probe) == probe, (stem, "different Lean definitions"))
                header = lean[:lean.index("namespace ")]
                count += 1
                print(f"{stem}: Racket and C admit g·Dg = −2, control = 6")
            print(f"{repo}: checked {len(inputs)} scalar specifications")
    require(count == 8 and len(probes) == 4, (count, len(probes)))
    if args.lean:
        combined = header + "\n".join(probes.values())
        result, diagnostics = check(("Scalars", "Diffusion.lean", combined.encode()))
        if result["exit"] or result["missing"] or result["extra"] or result["theorems"] != 14:
            raise SystemExit(f"{result}\n{diagnostics}")
        print("Lean checked four distinct negative quadratic forms and ten zero-gradient identities.")


if __name__ == "__main__":
    main()
