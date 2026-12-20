"""Reproduce the six-repository specification audit from the pinned Git objects."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess
import sys
import tempfile

from source import REVISIONS, git

HERE = Path(__file__).resolve().parent
GROUPS = {
    "scalars": ["AdvectionDiffusion", "BurgersEquation"],
    "fluids": ["CompressibleEuler", "IdealMHD"],
    "vlasov": ["ElectrostaticVlasov"],
    "maxwell": ["MaxwellEquations"],
}
ALL = [repo for group in GROUPS.values() for repo in group]


def fetch(folder, repo):
    root = folder / repo
    root.mkdir()
    git(root, "init", "-q")
    git(root, "fetch", "-q", "--no-tags", "--depth=1",
        f"https://github.com/lanyonai/{repo}.git", REVISIONS[repo])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--clones", type=Path, help="Use existing clones under this directory")
    ap.add_argument("--lean", action="store_true", help="Run with lake env after setup")
    ap.add_argument("--group", choices=list(GROUPS) + ["shared"])
    args = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        folder = (args.clones or Path(tmp)).resolve()
        if not args.clones:
            with ThreadPoolExecutor(max_workers=3) as pool:
                list(pool.map(lambda repo: fetch(folder, repo), GROUPS.get(args.group, ALL)))
        groups = [args.group] if args.group else [*GROUPS, "shared"]
        for group in groups:
            for part in (["structure", "faces", "volumes", "zero", "roundoff"] if group == "shared" else [group]):
                entry = HERE / ("structure.py" if part == "structure" else part + "/check.py")
                cmd = [sys.executable, entry, "--clones", folder]
                if args.lean and group in GROUPS:
                    cmd.append("--lean")
                subprocess.run(cmd, check=True)


if __name__ == "__main__":
    main()
