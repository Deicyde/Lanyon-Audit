"""A positive exact HLL speed gap rounds to zero in 21 binary64 C kernels."""
import argparse
from fractions import Fraction
import math
from pathlib import Path
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from source import REVISIONS, git, specs


ENERGY = float.fromhex("0x1.999999999999ap-4")
CONTROL = math.nextafter(ENERGY, math.inf)


def case(base, hll, model, axis):
    mom = "mom" if "mom" in model["state"] else "mom" + axis
    params = ".gas_gamma = 2"
    if "ch" in model["parameters"]:
        params += ", .ch = 1, .cp = 1"
    return f"""
  for (int control = 0; control <= 1; ++control) {{
    {base}_parameters p = {{{params}}};
    {base}_state u = {{.rho = 5, .{mom} = 1, .energy = control ? {CONTROL.hex()} : {ENERGY.hex()}}};
    {base}_coordinates c = {{0}};
    {hll}_wave_family w = {{0}};
    {hll}_speed_family s = {{0}};
    assert({base}_parameters_valid(&p) && {base}_state_valid(&u));
    {hll}_{axis}_speed_family(&c, &c, &u, &u, &p, &s);
    {hll}_{axis}_wave_family(&c, &c, &u, &u, &p, &w);
    bool ok = {hll}_{axis}_waves_consistent(&c, &u, &p);
    double pressure = u.energy - 0.5 * ((u.{mom} * u.{mom}) / u.rho);
    if (control) {{
      assert(pressure > 0 && s.speed1 < s.speed2 && ok);
      assert(w.wave1.wave_rho == 0 && w.wave2.wave_rho == 0);
    }} else {{
      assert(pressure == 0 && s.speed1 == 0.2 && s.speed2 == 0.2 && !ok);
      assert(isnan(w.wave1.wave_rho) && isnan(w.wave2.wave_rho));
    }}
  }}
"""


def run(work, root, repo, stem, model):
    raw = git(root, "show", f"{REVISIONS[repo]}:implementations/{stem}.c")
    hll = re.search(rb"^(\w+)_x_wave_family\(", raw, re.M)[1].decode()
    base = stem.split("_dg_")[0]
    driver = """#include <assert.h>
#include <float.h>
#include <math.h>
#define main upstream_main
#include "solver.c"
#undef main
_Static_assert(FLT_RADIX == 2 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024,
               "This test requires binary64 double");
int main(void) {
"""
    driver += "".join(case(base, hll, model, axis) for axis in model["coordinates"])
    (work / "solver.c").write_bytes(raw)
    (work / "probe.c").write_text(driver + "  return 0;\n}\n")
    subprocess.run(["cc", "-std=c11", "-O2", "-fno-fast-math", "-ffp-contract=off",
                    "probe.c", "-lm", "-o", "probe"], check=True, cwd=work)
    subprocess.run([work / "probe"], check=True, cwd=work)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, required=True)
    args = parser.parse_args()
    pressure = Fraction.from_float(ENERGY) - Fraction(1, 10)
    if pressure != Fraction(1, 180143985094819840) or CONTROL <= ENERGY:
        raise ValueError("Expected binary64 energies")
    print(f"Exact pressure of stored input = {pressure}. Control E = {CONTROL.hex()}.")
    with tempfile.TemporaryDirectory() as tmp:
        for repo, expected in [("CompressibleEuler", (7, 12)), ("IdealMHD", (14, 24))]:
            files = directions = 0
            for stem, (model, *_) in specs(repo, args.clones).items():
                if "energy" not in model["state"]:
                    continue
                run(Path(tmp), args.clones / repo, repo, stem, model)
                files += 1
                directions += len(model["coordinates"])
            if (files, directions) != expected:
                raise ValueError((repo, files, directions))
            print(f"{repo}: {files} variants, {directions} directions. Equal HLL speeds, "
                  "two NaN density waves and failed wave consistency. All controls passed.")


if __name__ == "__main__":
    main()
