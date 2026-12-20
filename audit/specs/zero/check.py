"""Reproduce 0/0 in the pinned Lax–Friedrichs waves, with paired controls."""
import argparse
import math
from pathlib import Path
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from source import REVISIONS, git, specs


def evaluate(expr, env):
    """Only the operations in the assumptions, speeds and f-wave formulas."""
    if isinstance(expr, str):
        return env[expr]
    if not isinstance(expr, list):
        return expr
    op, *args = expr
    xs = [evaluate(arg, env) for arg in args]
    if op == "/":
        if xs == [0, 0]:
            raise ZeroDivisionError("0/0")
        if xs[1] == 0:
            raise ValueError(xs)
        return xs[0] / xs[1]
    if op == "-":
        return -xs[0] if len(xs) == 1 else xs[0] - xs[1]
    if op == ">":
        return xs[0] > xs[1]
    if op == "abs":
        return abs(xs[0])
    return {"+": sum, "*": math.prod, "max": max}[op](xs)


def inputs(model, speed):
    """Both sides are identical. Set speed to zero or one in every direction."""
    coordinates = {k: speed if k.startswith("v") else 0 for k in model["coordinates"]}
    state = dict.fromkeys(model["state"], speed)
    if "burgers" not in model["name"]:
        state["f"] = 1
    params = {}
    for k in model["parameters"]:
        if k.startswith("a"):
            params[k] = speed
        elif k in ("nu", "D", "m", "q") or k[-1] == k[-2]:
            params[k] = 1
        else:
            params[k] = 0
    return coordinates, state, params


def racket_case(model, lf, case, speed):
    coords, state, params = case
    env = {**coords, **state, **params}
    for key in ("state-assumptions", "parameters-assumptions"):
        if not all(evaluate(expr, env) for expr in model[key]):
            raise ValueError((key, env))
    for suffix in ("_L", "_R"):
        env.update({k+suffix: v for k, v in {**coords, **state}.items()})
    if model["state"][0] != "f" or len(lf["waves"]) != len(coords):
        raise ValueError("Unexpected layout")
    for i, axis in enumerate(coords):
        if [evaluate(e, env) for e in lf["speeds"][i]] != [-speed, speed]:
            raise ValueError((axis, "unexpected speeds"))
        first, second = lf["waves"][i]
        for wave in (first, second):
            try:
                value = evaluate(wave[0], env)
            except ZeroDivisionError:
                if speed == 0:
                    continue
                raise
            if speed == 0 or value != 0:
                raise ValueError((axis, speed, value))


def c_case(model, case, speed):
    base = model["name"].replace("-", "_")
    lf = base + "_lax_friedrichs"

    def fields(mapping):
        return ", ".join(f".{k}={v}" for k, v in mapping.items())

    coords, state, params = case
    body = f"""
  {{
    {base}_coordinates c = {{ {fields(coords)} }};
    {base}_state u = {{ {fields(state)} }};
    {base}_parameters p = {{ {fields(params)} }};
    if (!{base}_state_valid(&u) || !{base}_parameters_valid(&p)) return 1;
"""
    for i, axis in enumerate(coords):
        body += f"""
    {{
      {lf}_wave_family w = {{0}};
      {lf}_{axis}_wave_family(&c, &c, &u, &u, &p, &w);
      double a = w.wave1.wave_f, b = w.wave2.wave_f;
      bool ok = {lf}_{axis}_waves_consistent(&c, &u, &p);
      if (!({speed} ? (a == 0 && b == 0 && ok) : (isnan(a) && isnan(b) && !ok))) {{
        fprintf(stderr, "{base} {axis} speed={speed} waves=%g,%g consistent=%d\\n", a, b, ok);
        return {i+2};
      }}
    }}
"""
    return body + "  }\n"


def run(work, repo, root, stem, model, lf):
    body = ""
    for speed in (0, 1):
        case = inputs(model, speed)
        racket_case(model, lf, case, speed)
        body += c_case(model, case, speed)
    source = git(root, "show", f"{REVISIONS[repo]}:implementations/{stem}.c")
    (work/"upstream.c").write_bytes(source)
    (work/"test.c").write_text("""#include <stdio.h>
#define main upstream_main
#include "upstream.c"
#undef main
int main(void) {
""" + body + "  return 0;\n}\n")
    subprocess.run(["cc", "-std=c11", "-O2", "-fno-fast-math", "-ffp-contract=off",
                    work/"test.c", "-lm", "-o", work/"test"], check=True)
    subprocess.run([work/"test"], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True)
    args = parser.parse_args()
    groups = {"AdvectionDiffusion": (21, 36), "BurgersEquation": (21, 36),
              "ElectrostaticVlasov": (8, 28)}
    with tempfile.TemporaryDirectory() as work:
        for repo, counts in groups.items():
            data = specs(repo, args.clones)
            dirs = 0
            for stem, (model, lf, *_) in data.items():
                run(Path(work), repo, args.clones/repo, stem, model, lf)
                dirs += len(model["coordinates"])
            if (len(data), dirs) != counts:
                raise ValueError((repo, len(data), dirs))
            print(f"{repo}: {len(data)} files, {dirs} directions. Racket 0/0, C NaNs and "
                  "failed consistency at speed 0. All speed-1 controls passed.", flush=True)


if __name__ == "__main__":
    main()
