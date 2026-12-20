"""Check the Euler and ideal MHD witnesses in all 28 pinned solver variants."""
import argparse
from fractions import Fraction as Q
from math import isqrt
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1]), str(HERE.parent)]
from check import REVISIONS, check, git
from source import specs


def require(condition, detail):
    if not condition:
        raise ValueError(detail)


class NegativeRoot(Exception):
    pass


def dual(expr, env, direction):
    """Value and directional derivative. Only the fluxes require derivatives."""
    if isinstance(expr, str):
        return Q(env[expr]), Q(direction.get(expr, 0))
    if not isinstance(expr, list):
        return Q(str(expr)), Q(0)
    op, *args = expr
    (a, da), *rest = [dual(x, env, direction) for x in args]
    if op == "-" and not rest:
        return -a, -da
    if op == "sqrt":
        if a < 0:
            raise NegativeRoot(a)
        r = Q(isqrt(a.numerator), isqrt(a.denominator))
        require(r * r == a and not direction, ("unexpected square root", a))
        return r, Q(0)
    for b, db in rest:
        if op == "+":
            a, da = a + b, da + db
        elif op == "-":
            a, da = a - b, da - db
        elif op == "*":
            a, da = a * b, a * db + da * b
        elif op == "/":
            a, da = a / b, (da * b - a * db) / (b * b)
        else:
            require(not direction, op)
            a = {"min": min, "max": max, ">": Q.__gt__, ">=": Q.__ge__,
                 "<=": Q.__le__}[op](a, b)
    return a, da


def values(expressions, env):
    return [dual(e, env, {})[0] for e in expressions]


def sample(model, **overrides):
    env = dict.fromkeys(model["state"], 0)
    env.update(rho=1, gas_gamma=2, vt=1, cp=1, ch=1)
    env.update(overrides)
    for key in ("state-assumptions", "parameters-assumptions"):
        require(all(values(model[key], env)), (key, env))
    return env


def hll_bounds(riemann, i, env):
    sides = {k + suffix: v for suffix in ("_L", "_R") for k, v in env.items()}
    return values(riemann["speeds"][i], {**env, **sides})


def check_flux(model, i, env, direction, expected):
    """Check every component of J times the direction, including the zero rows."""
    flux = model["fluxes"][i]
    result = [dual(e, env, direction)[1] for e in flux]
    target = [expected.get(k, 0) for k in model["state"]]
    require(result == target, (result, target))


def initializer(keys, env):
    return "{" + ", ".join(f".{k} = {float(env[k])}" for k in keys) + "}"


def c_probe(base, solver, model, axis, env, waves=None, bounds=None):
    """Run the original validators and routines. All expected finite values are dyadic."""
    code = f"""
  {{
    {base}_state u = {initializer(model['state'], env)};
    {base}_parameters p = {initializer(model['parameters'], env)};
    assert({base}_state_valid(&u) && {base}_parameters_valid(&p));
    {base}_wavespeed w = {{0}};
    {base}_{axis}_wavespeed(&c, &p, &u, &w);
"""
    if waves is None:
        index = 2 if "psi" in model["state"] else 1
        code += f"    assert(isnan(w.mu{index}));\n"
    else:
        for j, value in enumerate(waves, 1):
            code += f"    assert(w.mu{j} == {float(value)});\n"
        code += f"""    {solver}_speed_family h = {{0}};
    {solver}_{axis}_speed_family(&c, &c, &u, &u, &p, &h);
    assert(h.speed1 == {float(bounds[0])} && h.speed2 == {float(bounds[1])});
"""
    return code + "  }\n"


def check_reconstruction(model, reconstruction, i, axis, mom, base):
    """All three inputs have strictly positive thermal energy, yet the face does not."""
    left = sample(model, energy=Q(5, 8))
    center = sample(model, energy=Q(5, 8), **{mom: 1})
    right = sample(model, energy=Q(5, 2), **{mom: 2})
    stencil = dict(center)
    for side, state in [("_L", left), ("_R", right)]:
        stencil.update({k+side: v for k, v in state.items()})
    fields = model["state"]
    face = dict(center)
    output = values(reconstruction["right-reconstruction"][i], stencil)
    require(len(output) == len(fields), fields)
    face.update(zip(fields, output))
    require(face == {**center, mom: Q(3, 2)}, face)
    pressures = [u["energy"] - u[mom]**2 / (2 * Q(u["rho"]))
                 for u in (left, center, right, face)]
    require(pressures == [Q(5, 8), Q(1, 8), Q(1, 2), Q(-1, 2)], pressures)
    negative_root(model, i, face, -1)
    converted = ", ".join(f".{k} = r.reconstruction_{k}" for k in fields)
    index = 2 if "psi" in fields else 1
    return f"""
  {{
    {base}_state l = {initializer(fields, left)};
    {base}_state u = {initializer(fields, center)};
    {base}_state h = {initializer(fields, right)};
    {base}_parameters p = {initializer(model["parameters"], center)};
    assert({base}_state_valid(&l) && {base}_state_valid(&u) && {base}_state_valid(&h));
    assert({base}_parameters_valid(&p));
    {base}_coordinates cl = {{.{axis} = -1}}, cr = {{.{axis} = 1}};
    {base}_minmod_reconstruction r = {{0}};
    {base}_minmod_{axis}_right_reconstruction(&cl, &c, &cr, &l, &u, &h, &p, &r);
    {base}_state face = {{{converted}}};
    assert({base}_state_valid(&face) && face.rho == 1 && face.{mom} == 1.5 && face.energy == 0.625);
    {base}_wavespeed w = {{0}};
    {base}_{axis}_wavespeed(&c, &p, &face, &w);
    assert(isnan(w.mu{index}));
  }}
"""


def negative_root(model, i, env, target):
    try:
        values(model["wavespeeds"][i], env)
    except NegativeRoot as exc:
        require(exc.args == (target,), exc)
    else:
        raise ValueError("expected a negative acoustic radicand")


def cases(model, riemann, base, solver, reconstruction):
    for i, axis in enumerate(model["coordinates"]):
        mom = "mom" if "mom" in model["state"] else "mom" + axis
        magnetic = "B" + axis
        cleaning = "psi" in model["state"]
        if "energy" in model["state"]:
            bad = sample(model, energy=1, **{mom: 2})
            negative_root(model, i, bad, -2)
            if reconstruction:
                yield check_reconstruction(model, reconstruction, i, axis, mom, base)
            yield c_probe(base, solver, model, axis, bad)

        if cleaning:
            # Cleaning waves outside the HLL interval at positive pressure.
            env = sample(model, energy=Q(1, 8))
            for sign in [-1, 1]:
                check_flux(model, i, env, {magnetic: 1, "psi": sign},
                           {magnetic: sign, "psi": 1})
            waves = [-1, Q(-1, 2), 0, 0, 0, 0, 0, Q(1, 2), 1]
            bounds = [Q(-1, 2), Q(1, 2)]
            # Nontrivial Jordan chain at eigenvalue 1, even with ch > 0.
            resonance = sample(model, energy=Q(5, 8), **{magnetic: Q(1, 2)})
            v = {"rho": 1, mom: 1, "energy": 1}
            w = {"rho": -1, "energy": -1, magnetic: -2, "psi": -2}
            check_flux(model, i, resonance, v, v)
            check_flux(model, i, resonance, w, {mom: 1, magnetic: -2, "psi": -2})
            # At the allowed ch = 0 endpoint the cleaning block itself is nilpotent.
            endpoint = sample(model, energy=Q(1, 8), ch=0)
            check_flux(model, i, endpoint, {"psi": 1}, {magnetic: 1})
            check_flux(model, i, endpoint, {magnetic: 1}, {})
        else:
            env = sample(model, **{mom: 2, "energy": Q(5, 2)})
            n = len(model["state"])
            waves, bounds = [1] + [2] * (n - 2) + [3], [1, 3]
            if magnetic in model["state"]:
                # Stationary field in the full conservative state space.
                check_flux(model, i, env, {magnetic: 1}, {})
            else:
                # Positive-pressure Euler control. Both acoustic modes.
                for speed in bounds:
                    v = {"rho": 1, mom: speed}
                    if "energy" in model["state"]:
                        v["energy"] = 3 + 2 * (speed - 2)
                    check_flux(model, i, env, v, {k: speed*x for k, x in v.items()})
        require(values(model["wavespeeds"][i], env) == waves, (base, axis, waves))
        require(hll_bounds(riemann, i, env) == bounds, (base, axis, bounds))
        yield c_probe(base, solver, model, axis, env, waves, bounds)


def verify(repo, stem, blocks, root, tmp):
    model, riemann = blocks[:2]
    base = stem.split("_dg_")[0]
    data = git(root, "show", f"{REVISIONS[repo]}:implementations/{stem}.c")
    solver = re.search(rb"^(\w+)_x_speed_family\(", data, re.M)[1].decode()
    driver = f"""#include <assert.h>
#define main upstream_main
#include "solver.c"
#undef main
int main(void) {{
  {base}_coordinates c = {{0}};
"""
    reconstruction = blocks[2] if stem == base else None
    driver += "".join(cases(model, riemann, base, solver, reconstruction)) + "  return 0;\n}\n"
    (tmp / "solver.c").write_bytes(data)
    (tmp / "probe.c").write_text(driver)
    subprocess.run(["cc", "-std=c11", "-O0", "probe.c", "-lm", "-o", "probe"],
                   cwd=tmp, check=True)
    subprocess.run([tmp / "probe"], cwd=tmp, check=True)


def lean(clones, repo, path, filename):
    original = git(clones / repo, "show", f"{REVISIONS[repo]}:{path}")
    probe = original + b"\n\n" + (HERE / filename).read_bytes()
    result, diagnostics = check((repo, path, probe))
    if result["exit"] or result["missing"] or result["extra"]:
        raise SystemExit(f"{result}\n{diagnostics}")
    print(f"Lean checked {filename} appended to {path}.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", required=True, type=Path)
    parser.add_argument("--lean", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        for repo in ("CompressibleEuler", "IdealMHD"):
            models = specs(repo, args.clones)
            require(len(models) == 14, repo)
            for stem, blocks in sorted(models.items()):
                verify(repo, stem, blocks, args.clones / repo, Path(tmp))
                print(f"Checked {stem} along {','.join(blocks[0]['coordinates'])}", flush=True)
    print("21 pressure domain gaps, 9 negative-pressure face reconstructions. 7 ordinary and 7 cleaning MHD variants. "
          "14 Euler controls. All 28 C probes passed.")
    if args.lean:
        lean(args.clones, "IdealMHD", "proofs/hyperbolic_ideal_mhd_1d.lean", "Jordan.lean")
        lean(args.clones, "CompressibleEuler", "proofs/compressible_euler_1d.lean", "Pressure.lean")


if __name__ == "__main__":
    main()
