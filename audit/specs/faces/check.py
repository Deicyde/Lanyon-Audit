"""Compare face reconstruction with point evaluation in the pinned two-coordinate C files."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from check import REVISIONS, git

EXPECTED = {"AdvectionDiffusion": 6, "BurgersEquation": 6, "CompressibleEuler": 4,
            "ElectrostaticVlasov": 2, "IdealMHD": 4, "MaxwellEquations": 4}


def probe(item):
    repo, path, data = item
    source = data.decode()
    dg, base = re.search(
        r'^(\w+)_x_left_reconstruction\(const double xi, const double eta, const (\w+)_coordinates \*C,',
        source, re.M).groups()
    fields = re.findall(r'double dg_state_(\w+)_0;', source)
    field = fields[0]
    pars = re.search(r'typedef struct \{([^}]*)\} ' + base + '_parameters;', source)[1]
    values = {'gas_gamma': 1.4, 'Dxy': 0, 'Dyx': 0, 'nu_xy': 0, 'nu_yx': 0}
    params = ', '.join(f'.{p}={values.get(p, 1)}' for p in re.findall(r'double (\w+);', pars))
    energy = ', .dg_state_energy_0=1.' if 'energy' in fields else ''
    trace = ', '.join(f'.{v}=left.dg_reconstruction_{v}' for v in fields)
    # η is mode 2 in degree one and mode 3 in degree two.
    eta = 2 if path.endswith('_p1.c') else 3
    test = f"""#include <stdio.h>
#define main lanyon_main
#include "upstream.c"
#undef main

int main(void) {{
    {base}_coordinates c = {{.x = -1.}};
    {base}_parameters p = {{{params}}};
    if (!{base}_parameters_valid(&p)) return 1;
    for (int swap = 0; swap <= 1; ++swap) {{
        {dg}_state u = {{.dg_state_{field}_0 = 2.,
            .dg_state_{field}_1 = 1 - swap, .dg_state_{field}_{eta} = swap{energy}}};
        {dg}_reconstruction left = {{0}};
        {base}_state eval = {{0}};
        {dg}_x_left_reconstruction(-1., 0., &c, &p, &u, &left);
        {dg}_evaluate_reference(-1., 0., &u, &eval);
        {base}_state face = {{{trace}}};
        if (!{base}_state_valid(&face) || !{base}_state_valid(&eval)) return 2;
        printf("%s face=%g point=%g ", swap ? "eta" : "xi", face.{field}, eval.{field});
        if (face.{field} != 1 + swap || eval.{field} != 2 - swap) return 3;
    }}
    return 0;
}}"""
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        (work / "upstream.c").write_bytes(data)
        (work / "probe.c").write_text(test)
        exe = work / 'probe'
        subprocess.run(['cc', '-std=c11', '-O2', work / 'probe.c', '-o', exe, '-lm'], check=True)
        run = subprocess.run([exe], capture_output=True, text=True)
        if run.returncode:
            raise ValueError(f"{repo}/{path}: exit {run.returncode}, {run.stdout} {run.stderr}")
        return f"{repo}/{path} {field} {run.stdout.strip()}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True, help="Parent directory of solver clones")
    args = parser.parse_args()
    items = []
    for repo, expected in EXPECTED.items():
        root = args.clones / repo
        rev = REVISIONS[repo]
        files = git(root, "ls-tree", "-r", "--name-only", rev, "--", "implementations").decode()
        paths = [p for p in files.splitlines() if re.search(r"_(2d|1x1v)_dg_p[12]\.c$", p)]
        if len(paths) != expected:
            raise ValueError(f"{repo}: expected {expected} two-coordinate DG files, got {len(paths)}")
        items.extend((repo, path, git(root, "show", f"{rev}:{path}")) for path in paths)
    with ThreadPoolExecutor(4) as pool:
        for line in pool.map(probe, items):
            print(line, flush=True)
    print(f"Reproduced both disagreements in {len(items)} files across {len(EXPECTED)} repositories.")


if __name__ == "__main__":
    main()
