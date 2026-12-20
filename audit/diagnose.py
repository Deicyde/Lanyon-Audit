"""Isolate failures in temporary copies, separate from the original Lean replay."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess
import tempfile

from check import REVISIONS, check, files, git

HERE = Path(__file__).resolve().parent


def verify_copy(item):
    repo, path, source = item
    result, diagnostics = check(item)
    if result["exit"] or result["extra"] or result["missing"]:
        raise SystemExit(f"{result}\n{diagnostics}")
    print(f"Modified copy only: {repo}/{path}, "
          f"{result['theorems']} theorems and {result['lemmas']} lemmas check.", flush=True)


def probe(root, repo, name, directory, test, include):
    print(f"C check: {repo}/{name}.c", flush=True)
    c_source = git(root, "show", f"{REVISIONS[repo]}:implementations/{name}.c")
    (directory / include).write_bytes(c_source)
    exe = directory / "probe"
    subprocess.run(["cc", "-std=c11", "-O2", "-I", directory,
                    HERE / test, "-lm", "-o", exe], check=True)
    subprocess.run([exe], check=True)


def insert_zero(source, previous, missing, count):
    before = f"    {previous} := 0\n  }}".encode()
    after = f"    {previous} := 0\n    {missing} := 0\n  }}".encode()
    if source.count(before) != count:
        raise SystemExit(f"Unexpected source layout at {previous}")
    return source.replace(before, after)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, help="Parent directory of existing Git clones")
    parser.add_argument("--c-only", action="store_true")
    args = parser.parse_args()
    copies = []
    with tempfile.TemporaryDirectory() as tmp:
        directory = Path(tmp)
        for repo, stems in [
            ("MaxwellEquations", ["hyperbolic_maxwell_2d"]),
            ("IdealMHD", ["ideal_mhd_2d", "ideal_mhd_2d_dg_p1", "ideal_mhd_2d_dg_p2"]),
        ]:
            sources = {path: data for _, path, data in files(repo, directory, args.clones)}
            root = (args.clones or directory) / repo
            for name in stems:
                path = f"proofs/{name}.lean"
                source = sources[path]
                if repo == "MaxwellEquations":
                    probe(root, repo, name, directory, "psi_test.c", name + ".c")
                    source = insert_zero(source, "diffusive_flux_phi", "diffusive_flux_psi", 2)
                else:
                    probe(root, repo, name, directory, "mhd_test.c", "mhd_variant.c")
                    source = insert_zero(source, "mu7", "mu8", 1)
                    source = insert_zero(source, "lambda7", "lambda8", 1)
                copies.append((repo, path, source))
    if args.c_only:
        return

    # Drop exactly the two disputed GR declarations, including their attempted proofs.
    name = "gr_hyperbolic_maxwell_2d_dg_p2.lean"
    lines = (HERE.parent / "upstream" / name).read_bytes().splitlines(keepends=True)
    if not (lines[7373].startswith(b"theorem xVolumeIntegralLinearityPreservation ")
            and lines[7522].startswith(b"theorem yVolumeIntegralLinearityPreservation ")
            and lines[7671].startswith(b"end gr_hyperbolic_maxwell_2d_p2_modal_dg")):
        raise SystemExit("Unexpected GR Maxwell layout")
    remaining = b"".join(lines[:7373] + lines[7670:])
    copies.insert(0, ("GeneralRelativisticMaxwell", f"proofs/{name}", remaining))
    with ThreadPoolExecutor(max_workers=2) as pool:
        list(pool.map(verify_copy, copies))


if __name__ == "__main__":
    main()
