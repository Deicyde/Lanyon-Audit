"""Compare all six repositories' pinned C DG volumes with tensor-product quadrature.

Python evaluates the polynomials and integrates the reported physical fluxes.
Each quadrature holds the physical coordinates fixed, as in the C interface.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import math
import re
import subprocess
import sys
import tempfile
from random import Random
from itertools import product

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from check import REVISIONS, git

EXPECTED = {"AdvectionDiffusion": 12, "BurgersEquation": 12, "CompressibleEuler": 8,
            "ElectrostaticVlasov": 2, "IdealMHD": 8, "MaxwellEquations": 8}
TESTS = 12
TOL = 1e-12


def check_volume(item):
    repo, path, blob = item
    source = blob.decode()
    dg, base = re.search(
        r'^(\w+)_x_volume_integral\(const (\w+)_coordinates \*C,',
        source, re.M).groups()
    fields = re.findall(r'double dg_state_(\w+)_0;', source)
    pars = re.search(r'typedef struct \{([^}]*)\} ' + base + '_parameters;', source)[1]
    values = {'gas_gamma': 1.4, 'Dxy': 0, 'Dyx': 0, 'nu_xy': 0, 'nu_yx': 0,
              'c': 1.5, 'chi': 0.3, 'gamma': 0.8, 'ch': 0.7, 'ay': -0.6}
    params = ', '.join(f'.{p}={values.get(p, 1)}' for p in re.findall(r'double (\w+);', pars))
    coords = re.search(r'typedef struct \{([^}]*)\} ' + base + '_coordinates;', source)[1]
    axes = re.findall(r'double (\w+);', coords)
    if not fields or len(axes) not in (1, 2):
        raise ValueError(f'Unexpected state or coordinate type in {path}')
    # Use p+1 points and p+1 basis functions per reference coordinate.
    n = int(path.stem[-1]) + 1
    a = math.sqrt(1/3) if n == 2 else math.sqrt(3/5)
    nodes = [(-a, 1), (a, 1)] if n == 2 else [(-a, 5/9), (0., 8/9), (a, 5/9)]
    points = list(product(nodes, repeat=len(axes)))
    modes = [(i % n, i // n)[:len(axes)] for i in range(n**len(axes))]

    def basis(x, i, derivative):
        return ([0., 1., 3*x] if derivative else [1., x, (3*x*x-1.)/2])[i]

    def phi(point, mode, axis=-1):
        return math.prod(basis(x, i, j == axis)
                         for j, ((x, _), i) in enumerate(zip(point, mode)))

    # Keep density and energy positive for the validation checks.
    mean = {'f':2., 'rho':1.6, 'energy':4.5}
    rng = Random(4357)
    samples = []
    for _ in range(TESTS):
        u = [[(mean.get(v, 0.1) if i == 0 else 0.) + rng.uniform(-.045, .045)
              for i in range(len(modes))] for v in fields]
        samples += [c for v in u for c in v]
        for pt in points:
            samples += [sum(c*phi(pt, m) for c, m in zip(v, modes)) for v in u]
    u_fields = [f'dg_state_{v}_{i}' for v in fields for i in range(len(modes))]
    v_fields = [f'dg_volume_integral_{v}_{i}' for v in fields for i in range(len(modes))]

    def read(name, names):
        return '\n'.join(f'if (scanf("%lf", &{name}.{f})!=1) return 2;' for f in names)

    def write(name, names):
        return '\n'.join(f'printf("%.17g\\n", {name}.{f});' for f in names)

    def reset(name, names):
        return ' '.join(f'{name}.{f} = NAN;' for f in names)

    flux_fields = ['flux_' + f for f in fields]
    volumes = ''.join(reset('vol', v_fields) + f'{dg}_{ax}_volume_integral(&c,&p,&u,&vol);'
                      + write('vol', v_fields) for ax in axes)
    fluxes = ''.join(reset('flux', flux_fields) + f'{base}_{ax}_flux(&c,&p,&q,&flux);'
                     + write('flux', flux_fields) for ax in axes)
    # The C wrapper only evaluates the supplied flux and volume helpers.
    # All modal evaluation and integration for the reference are in Python.
    text = f"""#include <stdio.h>
#include <math.h>
#define main lanyon_main
#include "upstream.c"
#undef main
int main(void) {{
    {base}_coordinates c={{{', '.join('.'+ax+'=0.75' for ax in axes)}}};
    {base}_parameters p={{{params}}};
    {base}_state q;
    {base}_flux flux = {{0}};
    {dg}_state u;
    {dg}_volume_integral vol = {{0}};
    if (!{base}_parameters_valid(&p)) return 1;
    for (int t=0;t<{TESTS};t++) {{
        {read('u',u_fields)}
        {volumes}
        for (int i=0;i<{len(points)};i++) {{
            {read('q',fields)}
            if (!{base}_state_valid(&q)) return 1;
            {fluxes}
        }}
    }}
    return 0;
}}"""
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / 'upstream.c').write_bytes(blob)
        f = Path(d) / 'test.c'
        f.write_text(text)
        prog = Path(d) / 'test'
        subprocess.run(['cc', '-std=c11', '-O1', str(f), '-o', str(prog), '-lm'], check=True)
        out = subprocess.check_output([str(prog)], input=' '.join(map(str, samples)), text=True)
    data = iter(map(float, out.split()))
    maxerr = 0.
    mismatches = set()
    for trial in range(TESTS):
        act = [[[next(data) for _ in modes] for _ in fields] for _ in axes]
        flux = [[[next(data) for _ in fields] for _ in axes] for _ in points]
        for a in range(len(axes)):
            for j in range(len(fields)):
                for k, mode in enumerate(modes):
                    ref = sum(math.prod(w for x, w in pt) * phi(pt, mode, a) * fl[a][j]
                              for pt, fl in zip(points, flux))
                    diff = abs(ref-act[a][j][k])
                    if not math.isfinite(diff):
                        raise ValueError(f"{repo}/{path}: nonfinite difference in trial {trial}")
                    maxerr = max(maxerr, diff)
                    if diff > TOL:
                        mismatches.add((axes[a], fields[j], k))
    if next(data, None) is not None:
        raise ValueError(f"{repo}/{path}: unexpected extra output")
    expected = {("vx", "f", 3)} if path.stem == "es_vlasov_1x1v_dg_p1" else set()
    if mismatches != expected:
        raise ValueError(f"{repo}/{path}: got {mismatches}, expected {expected}")
    return f"{repo}/{path} max_abs_error={maxerr:.6g} mismatches={sorted(mismatches)}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True, help="Parent directory of solver clones")
    args = parser.parse_args()
    jobs = []
    for repo, expected in EXPECTED.items():
        root = args.clones / repo
        rev = REVISIONS[repo]
        tree = git(root, "ls-tree", "-r", "--name-only", rev, "--", "implementations")
        paths = [p for p in tree.decode().splitlines() if re.search(r"_dg_p[12]\.c$", p)]
        if len(paths) != expected:
            raise ValueError(f"{repo}: expected {expected} DG files, got {len(paths)}")
        jobs.extend((repo, Path(p), git(root, "show", f"{rev}:{p}")) for p in paths)
    with ThreadPoolExecutor(4) as pool:
        for result in pool.map(check_volume, jobs):
            print(result, flush=True)
    print(f"Checked {len(jobs)} files and {TESTS * len(jobs)} states. "
          "Only Vlasov P1 velocity mode 3 of f exceeded the tolerance.")


if __name__ == "__main__":
    main()
