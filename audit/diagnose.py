"""Isolate the Maxwell failures in temporary copies, separate from the original replay."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from check import REVISIONS, check, files, git

REPO = "MaxwellEquations"
REV = REVISIONS[REPO]
BASENAME = "hyperbolic_maxwell_2d"
PATH = f"proofs/{BASENAME}.lean"


def verify_copy(repo, path, source, change):
    result, diagnostics = check((repo, path, source))
    if result["exit"] or result["extra"] or result["missing"]:
        raise SystemExit(f"{result}\n{diagnostics}")
    print(f"Modified copy of {repo} only: {change}, "
          f"{result['theorems']} theorems and {result['lemmas']} lemmas check.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, help="Parent directory of existing Git clones")
    parser.add_argument("--c-only", action="store_true")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        directory = Path(tmp)
        source = next(data for _, path, data in files(REPO, directory, args.clones)
                      if path == PATH)
        root = (args.clones or directory) / REPO
        c_source = git(root, "show", f"{REV}:implementations/{BASENAME}.c")
        (directory / f"{BASENAME}.c").write_bytes(c_source)
        exe = directory / "probe"
        subprocess.run(["cc", "-std=c11", "-O2", "-I", directory,
                        Path(__file__).with_name("psi_test.c"), "-lm", "-o", exe], check=True)
        subprocess.run([exe], check=True)
    if args.c_only:
        return
    # Only the two output literals in the independent copy are changed.
    last = b"    diffusive_flux_phi := 0\n  }"
    if source.count(last) != 2:
        raise SystemExit("Unexpected diffusive flux definitions")
    modified = source.replace(last, b"    diffusive_flux_phi := 0\n    diffusive_flux_psi := 0\n  }")
    verify_copy(REPO, PATH, modified, "after inserting both missing zero fields")

    # Drop exactly the two disputed GR declarations, including their attempted proofs.
    name = "gr_hyperbolic_maxwell_2d_dg_p2.lean"
    original = (Path(__file__).resolve().parents[1] / "upstream" / name).read_bytes()
    lines = original.splitlines(keepends=True)
    if not (lines[7373].startswith(b"theorem xVolumeIntegralLinearityPreservation ")
            and lines[7522].startswith(b"theorem yVolumeIntegralLinearityPreservation ")
            and lines[7671].startswith(b"end gr_hyperbolic_maxwell_2d_p2_modal_dg")):
        raise SystemExit("Unexpected GR Maxwell layout")
    remaining = b"".join(lines[:7373] + lines[7670:])
    verify_copy("GeneralRelativisticMaxwell", f"proofs/{name}", remaining,
                "after omitting the x and y volume linearity declarations")


if __name__ == "__main__":
    main()
