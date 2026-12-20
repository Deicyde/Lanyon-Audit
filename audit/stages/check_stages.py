"""Reproduce the GR Maxwell stage-2 Dy mismatch in the pinned C and Lean."""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from check import REVISIONS, check, files, git

REPO = "GeneralRelativisticMaxwell"


def lean_probe(source, name, dim):
    """Keep the input types and the entire upstream SSP-RK3 namespace verbatim."""
    types = source[:source.index(b"structure Flux where")]
    ns = name + "_ssp_rk3"
    stages = source[source.index(f"namespace {ns}\n".encode()):]
    directions = ["x", "y", "source"] if dim == 2 else ["x", "y", "z", "source"]
    origin = "⟨0, 0⟩" if dim == 2 else "⟨0, 0, 0⟩"
    proofs = f"""
namespace {ns}
open {name}

private noncomputable def sampleState (dz lapse : Real) : State := {{
  Dx := 0, Dy := 0, Dz := dz, Bx := 0, By := 0, Bz := 0,
  alpha := lapse, beta_x := 0, beta_y := 0, beta_z := 0
}}
"""
    for direction in directions:
        proofs += f"""
theorem {direction}StageTwoDyMismatch :
    let C : Coordinates := {origin}
    let P : Parameters := ⟨1⟩
    let U0 := sampleState 0 1
    let U1 := sampleState 1 1
    let U2 := sampleState (1 / 2) 1
    let R := sampleState 1 0
    let dt : Real := 1
    let actual := ({direction}StageFamilyExprs C C C U0 U1 U2 R R R P dt).stage2.stage_Dy
    let expected := (3 / 4 : Real) * U0.Dy + (1 / 4 : Real) * (U1.Dy + dt * R.Dy)
    actual = 1 / 4 ∧ expected = 0 ∧ actual ≠ expected := by
  norm_num [sampleState, {direction}StageFamilyExprs]
"""
    return types + f"end {name}\n\n".encode() + stages + (proofs + f"\nend {ns}\n").encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--clones", type=Path, help="Parent directory of existing solver clones")
    parser.add_argument("--c-only", action="store_true", help="Skip the Lean proofs")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        sources = {path: data for _, path, data in files(REPO, work, args.clones)}
        root = (args.clones or work) / REPO
        for dim in (2, 3):
            name = f"gr_maxwell_{dim}d"
            path = f"proofs/{name}.lean"
            c = git(root, "show", f"{REVISIONS[REPO]}:implementations/{name}.c")
            (work / f"{name}.c").write_bytes(c)
            exe = work / f"probe{dim}"
            subprocess.run(["cc", "-std=c11", f"-DDIM={dim}", "-I", work,
                            HERE / "stage_test.c", "-lm", "-o", exe], check=True)
            subprocess.run([exe], check=True)
            if args.c_only:
                continue
            data = lean_probe(sources[path], name, dim)
            result, diagnostics = check((REPO, path, data))
            # Two original stage theorems and one mismatch per direction, including source.
            count = dim + 1
            if (result["theorems"] != 3 * count or result["exit"] or
                    result["missing"] or result["extra"]):
                raise SystemExit(f"{result}\n{diagnostics}")
            print(f"Lean {dim}D checked {2 * count} upstream stage theorems and "
                  f"{count} proofs of Dy = 1/4 versus 0.", flush=True)


if __name__ == "__main__":
    main()
