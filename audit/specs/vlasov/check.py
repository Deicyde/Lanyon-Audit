"""Test the pinned Vlasov Racket expressions, C output and optional Lean witness."""
import argparse
from itertools import product
import math
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from source import specs
from check import REVISIONS, check, git

REPO = "ElectrostaticVlasov"
P1 = "es_vlasov_1x1v_dg_p1"


def transport(name, model):
    """Match every flux and speed expression to the fixed-field equation."""
    nx, nv = map(int, re.search(r"(\d)x(\d)v", name).groups())
    space, velocity = "xyz"[:nx], "xyz"[:nv]
    coords = list(space) + ["v" + d for d in velocity]
    fields = ["f"] + ["E" + d for d in velocity]
    fluxes, speeds = [], []
    for d in space:
        fluxes.append([["*", "v" + d, "f"]] + [0] * nv)
        speeds.append(["v" + d] + [0] * nv)
    for d in velocity:
        force = ["*", "q", "E" + d]
        fluxes.append([["/", ["*", force, "f"], "m"]] + [0] * nv)
        speeds.append([["/", force, "m"]] + [0] * nv)
    for key, expected in (("coordinates", coords), ("state", fields),
                          ("fluxes", fluxes), ("wavespeeds", speeds)):
        if model[key] != expected:
            raise ValueError(f"{name} {key} differs from transport formula")
    return len(coords)


def evaluate(expr, env):
    """Arithmetic subset used by these two DG specifications."""
    if isinstance(expr, str):
        return env[expr]
    if not isinstance(expr, list):
        return expr
    op, *args = expr
    values = [evaluate(a, env) for a in args]
    if op == "+":
        return sum(values)
    if op == "-":
        return values[0] - sum(values[1:]) if len(values) > 1 else -values[0]
    if op == "*":
        return math.prod(values)
    if op == "/":
        return values[0] / values[1]
    if op == "sqrt":
        return math.sqrt(values[0])
    raise ValueError(op)


def basis(i, x, y):
    return (1, x, (3*x*x-1)/2)[i[0]] * (1, y, (3*y*y-1)/2)[i[1]]


def reference(n, i, j):
    """Tensor Gauss sum of flux times each basis derivative, with fixed vx=q=m=1."""
    a = 1 / math.sqrt(3) if n == 2 else math.sqrt(3/5)
    nodes = [(-a, 1), (a, 1)] if n == 2 else [(-a, 5/9), (0, 8/9), (a, 5/9)]
    out = [[0.] * (n*n) for _ in range(2)]
    for (x, wx), (y, wy) in product(nodes, repeat=2):
        f, e = basis(i, x, y), basis(j, x, y)
        for k in range(n*n):
            r, s = k % n, k // n
            out[0][k] += wx*wy * f * (0, 1, 3*x)[r] * basis((0, s), x, y)
            out[1][k] += wx*wy * f*e * basis((r, 0), x, y) * (0, 1, 3*y)[s]
    return out


def modes(n, i, j):
    env = dict(q=1, m=1, vx=1)
    for k in range(n*n):
        env[f"f_{k}"] = int(k == i)
        env[f"Ex_{k}"] = int(k == j)
    return env


def sweep(dg, n):
    """Probe each pair of field modes, each face and every output component."""
    errors = set()
    for i, j in product(range(n*n), repeat=2):
        env = modes(n, i, j)
        ij = [(k % n, k // n) for k in (i, j)]
        for side, sign in [("left", -1), ("right", 1)]:
            for axis, face in enumerate(dg[side + "-reconstruction"]):
                for t in (-1, 0, 1):
                    x, y = (sign, t) if axis == 0 else (t, sign)
                    got = [evaluate(expr, dict(env, xi=x, eta=y)) for expr in face]
                    if got != [basis(mode, x, y) for mode in ij]:
                        raise ValueError((n, side, axis, t, i, j, got))
        ref = reference(n, *ij)
        for axis, terms in enumerate(dg["volume-integrals"]):
            for mode, pair in enumerate(terms):
                for field, expr in enumerate(pair):
                    value = evaluate(expr, env)
                    target = 0 if field == 1 else ref[axis][mode]
                    if not math.isclose(value, target, abs_tol=1e-12, rel_tol=1e-12):
                        errors.add((axis, mode, field))
    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True, help="Parent directory of solver clones")
    parser.add_argument("--lean", action="store_true", help="Also check the real-number proofs")
    args = parser.parse_args()
    models = specs(REPO, args.clones)
    directions = sum(transport(stem, blocks[0]) for stem, blocks in models.items())
    if len(models) != 8 or directions != 28:
        raise ValueError((len(models), directions))
    print(f"Transport formulas match in all {directions} directions across {len(models)} specifications.")
    for n in (2, 3):
        dg = models[f"es_vlasov_1x1v_dg_p{n-1}"][2]
        errors = sweep(dg, n)
        if errors != ({(1, 3, 0)} if n == 2 else set()):
            raise ValueError((n, errors))
        print(f"P{n-1}: {n**4} mode pairs, faces agree, volume mismatches (axis, mode, field) = {sorted(errors)}")
    env = modes(2, 1, 0)
    env["f_0"] = 2
    actual = evaluate(models[P1][2]["volume-integrals"][1][3][0], env)
    if actual != 0:
        raise ValueError(actual)
    print("P1 Racket expression for f = 2 + xi returns 0, expected 4/3.", flush=True)

    def blob(path):
        return git(args.clones / REPO, "show", REVISIONS[REPO] + ":" + path)
    with tempfile.TemporaryDirectory() as directory:
        dest = Path(directory)
        (dest / (P1 + ".c")).write_bytes(blob("implementations/" + P1 + ".c"))
        exe = dest / "probe"
        subprocess.run(["cc", "-std=c11", "-O2", "-I", dest, HERE / "mixed_mode.c",
                        "-lm", "-o", exe], check=True)
        subprocess.run([exe], check=True)
    if args.lean:
        path = "proofs/" + P1 + ".lean"
        proof = blob(path) + b"\n\n" + (HERE / "MixedMode.lean").read_bytes()
        result, diagnostics = check((REPO, path, proof))
        if result["exit"] or result["missing"] or result["extra"]:
            raise SystemExit(f"{result}\n{diagnostics}")
        print("Lean checked the full P1 file, the mixed-mode discrepancy and the augmented Jacobian example.")


if __name__ == "__main__":
    main()
