"""Check the 1D GR Maxwell eigenpair against the full pinned Lean file."""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from check import REVISIONS, check, files, git

REPO = "GeneralRelativisticMaxwell"
PATH = "proofs/gr_hyperbolic_maxwell_1d.lean"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, help="Parent directory of existing Git clones")
    parser.add_argument("--c-only", action="store_true", help="Run just the C reproduction")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        source = next(data for _, path, data in files(REPO, Path(tmp), args.clones)
                      if path == PATH)
        root = (args.clones or Path(tmp)) / REPO
        impl = "gr_hyperbolic_maxwell_1d.c"
        (Path(tmp) / impl).write_bytes(git(root, "show", f"{REVISIONS[REPO]}:implementations/{impl}"))
        exe = Path(tmp) / "spectrum_test"
        subprocess.run(["cc", "-std=c11", "-O2", "-I", tmp, HERE / "spectrum_test.c",
                        "-lm", "-o", exe], check=True)
        subprocess.run([exe], check=True)
    if args.c_only:
        return
    proof = (HERE / "Spectrum.lean").read_bytes()
    result, diagnostics = check((REPO, PATH, source + b"\n\n" + proof))
    if result["exit"] or result["missing"] or result["extra"]:
        raise SystemExit(f"{result}\n{diagnostics}")
    print(f"Checked {REPO}@{REVISIONS[REPO]}/{PATH} plus Spectrum.lean")
    print("All 12 Jacobian rows give Jv = v/2. Each reported speed has magnitude 0 or 1/4.")


if __name__ == "__main__":
    main()
