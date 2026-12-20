"""Test all 14 non-GR Maxwell specifications and the seven cleaning solvers in C."""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from source import REVISIONS, git, specs
from check import check

REPO = "MaxwellEquations"


def require(condition, context):
    if not condition:
        raise ValueError(context)


def value(x, env):
    if isinstance(x, str):
        return env[x]
    if not isinstance(x, list):
        return x
    op, *args = x
    a = [value(t, env) for t in args]
    if op == "-":
        return -a[0]
    if op == "*":
        return a[0] * a[1]
    if op == "abs":
        return abs(a[0])
    raise ValueError(op)


def test(stem, model, solver):
    """Compare all columns of the flux map and the listed spectra at the witness parameters."""
    cleaning = "phi" in model["state"]
    fields = ["Ex", "Ey", "Ez", "Bx", "By", "Bz"] + (["phi", "psi"] if cleaning else [])
    p = dict(c=2, chi=2, gamma=1)
    require(model["state"] == fields and not model["state-assumptions"], stem)
    for op, a, b in model["parameters-assumptions"]:
        x, y = value(a, p), value(b, p)
        require({">": x > y, ">=": x >= y, "<=": x <= y}[op], (stem, op, x, y))
    probes = 0
    for i, axis in enumerate(model["coordinates"]):
        j, k = (i + 1) % 3, (i + 2) % 3
        flux = model["fluxes"][i]
        for col in range(len(fields)):
            u = [int(b == col) for b in range(len(fields))]
            env = dict(p, **dict(zip(fields, u)))
            ref = [0] * len(fields)
            # Transverse electric and magnetic curls in cyclic order.
            ref[j], ref[k] = 4*u[k+3], -4*u[j+3]
            ref[j+3], ref[k+3] = -u[k], u[j]
            if cleaning:
                ref[i], ref[i+3], ref[6], ref[7] = 8*u[6], u[7], 2*u[i], 4*u[i+3]
            require([value(v, env) for v in flux] == ref, (stem, axis, col))
        speeds = sorted(value(v, p) for v in model["wavespeeds"][i])
        endpoints = [value(v, p) for v in solver["speeds"][i]]
        require(endpoints == [-2, 2], (stem, axis, endpoints))
        if cleaning:
            require(speeds == [-4, -2, -2, -2, 2, 2, 2, 4], (stem, axis, speeds))
            probes += 1
        else:
            require(speeds == [-2, -2, 0, 0, 2, 2], (stem, axis, speeds))
    return probes


def c_probe(root, stem, model):
    """Compare a flux eigenmode, the speed list, and the HLL endpoints along each axis."""
    base = model["name"].replace("-", "_")
    source = git(root, "show", f"{REVISIONS[REPO]}:implementations/{stem}.c")
    code = ['#define main upstream_main', '#include "upstream.c"', '#undef main',
            'int main(void) {', f'{base}_coordinates c = {{0}};',
            f'{base}_parameters p = {{.c=2, .chi=2, .gamma=1}};',
            f'{base}_state u = {{0}};',
            f'if (!{base}_parameters_valid(&p) || !{base}_state_valid(&u)) return 1;']
    for axis in model["coordinates"]:
        code.append(f"""
  {{
    {base}_state v = {{.E{axis}=2, .phi=1}};
    if (!{base}_state_valid(&v)) return 2;
    {base}_flux f = {{0}};
    {base}_wavespeed w = {{0}};
    {base}_hll_speed_family h = {{0}};
    {base}_{axis}_flux(&c,&p,&v,&f);
    {base}_{axis}_wavespeed(&c,&p,&u,&w);
    {base}_hll_{axis}_speed_family(&c,&c,&u,&v,&p,&h);
    if (w.mu4 != 4 || h.speed1 != -2 || h.speed2 != 2) return 3;
""")
        code.extend(f'    if (f.flux_{field} != 4*v.{field}) return 4;' for field in model["state"])
        code.append("  }")
    code.append("  return 0;\n}")
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        (d / "upstream.c").write_bytes(source)
        (d / "probe.c").write_text("\n".join(code))
        subprocess.run(["cc", "-std=c11", "-O2", "probe.c", "-lm", "-o", "probe"], cwd=d, check=True)
        subprocess.run([d / "probe"], check=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--clones", type=Path, required=True)
    ap.add_argument("--lean", action="store_true")
    args = ap.parse_args()
    root = args.clones / REPO
    inputs = specs(REPO, args.clones)
    hits, axes = [], 0
    for stem, blocks in inputs.items():
        count = test(stem, *blocks[:2])
        if count:
            c_probe(root, stem, blocks[0])
            hits.append(stem)
            axes += count
    require((len(inputs), len(hits), axes) == (14, 7, 12), hits)
    print("Maxwell: 14 specifications, 7 cleaning variants, 12 directions with speed 4 outside [-2,2] in Racket and C.")
    if args.lean:
        path = "proofs/hyperbolic_maxwell_1d.lean"
        src = git(root, "show", f"{REVISIONS[REPO]}:{path}")
        result, diag = check((REPO, path, src + b"\n" + (HERE / "Bounds.lean").read_bytes()))
        require(not (result["exit"] or result["missing"] or result["extra"]), (result, diag))
        print("Lean checked the 1D flux line and HLL discrepancy with the full upstream file.")


if __name__ == "__main__":
    main()
