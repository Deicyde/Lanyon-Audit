"""Reprove direct statements and exhibit nontrivial inputs for conservation.

Generated files retain original definitions and statement headers but no upstream
proof terms. The guard is matched to the speed definitions by scan.classify.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re

from scan import REVISIONS, analyze, blocks, fields, require, sources, statement
from check import check, declarations


def direct_proof(header, group, reason, name):
    if reason == "zero factor in every term":
        return f"by\n  simp [{name[0]}VolumeIntegralExprs]"
    atom = {"type_only": "⟨_, rfl⟩", "self_comparison": "le_refl _", "direct": "rfl"}[group]
    n = header.count("∧") + 1
    return atom if n == 1 else "⟨" + ", ".join([atom] * n) + "⟩"


def concrete_gap(text, repo, d):
    """Specialize each actual speed function and an actual component of each flux."""
    def record(typ, values, default="0"):
        return "⟨" + ", ".join(values.get(k, default) for k in fields(text, typ)) + "⟩"

    def state(side):
        if repo in ("IdealMHD", "CompressibleEuler"):
            values = {"rho": "4" if side else "1", "energy": "2" if side else "1/2"}
        elif repo in ("GeneralRelativisticMaxwell", "MaxwellEquations"):
            values = {v: str(side) for v in ("Dx", "Dy", "Dz", "Ex", "Ey", "Ez", "Bx", "By", "Bz")}
            values["alpha"] = "1"
        else:
            values = {"f": str(side), "Ex": "1", "Ey": "1", "Ez": "1"}
        return record("State", values)

    component = "f"
    if repo in ("IdealMHD", "CompressibleEuler"):
        component = "mom" if "mom" in fields(text, "State") else "mom" + d
    elif repo in ("GeneralRelativisticMaxwell", "MaxwellEquations"):
        component = ("D" if repo.startswith("General") else "E") + ("y" if d == "x" else "x")
    params = {k: "0" for k in fields(text, "Parameters")
              if re.fullmatch(r"(D|nu_)(xy|yx|yz|zy|xz|zx)", k)}
    params["gas_gamma"] = "2"
    return f"""theorem {d}GapWitness :
    let C : Coordinates := {record("Coordinates", {}, "1")}
    let P : Parameters := {record("Parameters", params, "1")}
    let L : State := {state(0)}
    let R : State := {state(1)}
    ({d}SpeedFamilyExprs C C L R P).speed1 = -1 ∧
    ({d}SpeedFamilyExprs C C L R P).speed2 = 1 ∧
    ({d}FluxExprs C P R).flux_{component} ≠ ({d}FluxExprs C P L).flux_{component} := by
  have hfour : Real.sqrt (4 : Real) = 2 := by
    rw [show (4 : Real) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num : (0 : Real) ≤ 2)]
  norm_num [{d}SpeedFamilyExprs, {d}FluxExprs, min_def, max_def,
    Real.sqrt_zero, Real.sqrt_one, hfour]

"""


def generate(item):
    repo, path, data = item
    text = data.decode()
    rows = analyze(item)
    targets = {n for n, row in rows.items() if row[0] in ("type_only", "self_comparison", "direct")}
    gaps = {n for n in rows if n.endswith("FluxConservative")}
    # Keep only definitions used by the new proofs. In particular no failed
    # upstream declarations and no repairs to incomplete records are imported.
    needed = set()
    for b in blocks(text):
        if b.startswith("theorem ") and b.split()[1] in targets:
            needed.update(re.findall(r"\b(\w+Exprs)\b", statement(b)))
    for n in gaps:
        d = n.removesuffix("FluxConservative")
        needed.update((d + "SpeedFamilyExprs", d + "FluxExprs"))
    chunks = []
    for b in blocks(text):
        if b.startswith("lemma "):
            continue
        if b.startswith("noncomputable def ") and b.split()[2] not in needed:
            continue
        if b.startswith("theorem "):
            n = b.split()[1]
            if n in targets:
                group, _, reason = rows[n][:3]
                hdr = statement(b)
                b = hdr + " := " + direct_proof(hdr, group, reason, n) + "\n\n"
            elif n in gaps:
                b = concrete_gap(text, repo, n.removesuffix("FluxConservative"))
            else:
                continue
        chunks.append(b)
    generated = "".join(chunks).encode()
    require(len(declarations(generated)) == len(targets) + len(gaps), path)
    return (repo, path, generated), len(targets), len(gaps)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--repo", choices=REVISIONS)
    p.add_argument("--clones", type=Path)
    p.add_argument("--emit", type=Path, help="Only export the generated standalone Lean files")
    p.add_argument("--jobs", type=int, default=2)
    args = p.parse_args()
    batch = [generate(item) for item in sources(args.clones, args.repo)]
    failed = []
    if args.emit:
        for (repo, path, data), _, _ in batch:
            out = args.emit / repo / path
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_bytes(data)
    else:
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            for result, diagnostics in pool.map(check, [item for item, _, _ in batch]):
                if result["exit"] or result["missing"] or result["extra"]:
                    failed.append(result["path"])
                    print(result, diagnostics[:3000], flush=True)
                else:
                    print("Checked", result["path"], result["theorems"], flush=True)
        require(not failed, failed)
    print("Exported" if args.emit else "Lean verified",
          sum(n for _, n, _ in batch), "replacement proofs and",
          sum(n for _, _, n in batch), "speed and flux witnesses.")


if __name__ == "__main__":
    main()
