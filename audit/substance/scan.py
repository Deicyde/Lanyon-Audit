"""Classify the statements that passed in the archived seven-repository replay.

This is a parser for the fixed generated source layout at revisions.json. It is
not a general Lean parser. Unknown statements, missing inputs and count mismatches
must stop the audit. The accompanying proofs.py checks the direct reductions.
"""
import argparse
from collections import Counter
import csv
import io
import json
from pathlib import Path
import re
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from check import REVISIONS, declarations, files

RESULTS = {(r["repo"], r["path"]): r for r in
           map(json.loads, (HERE.parent / "results.jsonl").read_text().splitlines())}
HEADER = re.compile(r"^(?:[ \t]*namespace |end |open |structure |noncomputable def |theorem |lemma )", re.M)


def require(ok, context):
    if not ok:
        raise ValueError(context)


def compact(text):
    return "".join(text.split())


def blocks(text):
    starts = [m.start() for m in HEADER.finditer(text)] + [len(text)]
    yield text[:starts[0]]
    for a, b in zip(starts, starts[1:]):
        yield text[a:b]


def fields(text, name):
    body = re.search(r"^structure " + name + r" where(.*?)(?=\n\S|\Z)", text, re.M | re.S)[1]
    return re.findall(r"^  (\w+) : Real", body, re.M)


def body_of(block):
    return block.split(" :=", 1)[1]


def statement(block):
    return block.split(":= by", 1)[0].rstrip()


def classify(repo, path, name, s, defs, state):
    """Return group, family and evidence. Each declaration goes into one group."""
    d, family = re.fullmatch(r"(Source|source|v?[xyz])([A-Z]\w*)", name).groups()
    ctx = (repo, path, name)
    def test(ok):
        require(ok, ctx)
    def same(left, right):
        test(compact(left) == compact(right))
    def output(f):
        return defs[d + f + "Exprs"]
    def result(group, reason):
        return group, family, reason

    # The only theorem hypothesis in these templates is the speed gap.
    if family != "FluxConservative":
        test(re.fullmatch(r"theorem \w+ (?:\(\w+\s*:\s*(?:Coordinates|State|Parameters|Real)\)\s*)+:\s*.+",
                          s, re.S))
        test("→" not in s and "≠" not in s)
    flat = " ".join(s.split())
    count = len(state)
    if family in ("Hyperbolicity", "Stability", "WaveStability"):
        source = d == "Source"
        eigen = d + ("JacobianEigenExprs" if source else "FluxJacobianEigenExprs")
        speed = d + ("SpeedExprs" if source else "WaveSpeedExprs")
        prefix = f"theorem {name} (C : Coordinates) (P : Parameters) (U : State) : "
        nums = range(1, count + 1)
        if family == "Hyperbolicity":
            same(s, prefix + " ∧ ".join(
                f"(∃ r{i} : Real, r{i} = ({eigen} C P U).lambda{i})" for i in nums))
            return result("type_only", "existing real as witness")
        same(s, prefix + " ∧ ".join(
            f"((abs ({speed} C P U).mu{i}) ≥ (abs ({eigen} C P U).lambda{i}))" for i in nums))
        same(re.sub(r"\bmu(\d+)", r"lambda\1", defs[speed]), defs[eigen])
        return result("self_comparison", "identical speed and eigenvalue formulas")

    if family == "DiffusiveFluxConsistency":
        inputs = re.findall(r"\b\w+ := (\S+)", s.split("{")[1].split("}")[0])
        test(inputs and set(inputs) == {"0"})
        test(all(f"(({d}DiffusiveFluxExprs C P U DU).diffusive_flux_{v}) = 0" in flat for v in state))
        vals = re.findall(r"^    diffusive_flux_\w+ := (.*)$", output("DiffusiveFlux"), re.M)
        test(len(vals) == count)
        if all(v.strip() == "0" for v in vals):
            return result("direct", "literal zero diffusion")
        test(any("DU." in line for line in output("DiffusiveFlux").splitlines()))
        return result("restricted", "zero gradient")

    if family in ("StageConsistency", "StageEquilibriumPreservation"):
        zero_step = family == "StageConsistency"
        if not zero_step:
            rhs = re.findall(r"\b\w+ := (\S+)", s.split("{")[1].split("}")[0])
            test(len(rhs) == count and set(rhs) == {"0"})
        dt = "0" if zero_step else "dt"
        call = f"{d}StageFamilyExprs C C C U U U U_RHS U_RHS U_RHS P {dt}"
        test(flat.count(call) == 3 * count)
        test(all(f".stage{j}.stage_{v}) = U.{v}" in flat for j in (1, 2, 3) for v in state))
        return result("restricted", "zero time step" if zero_step else "zero supplied RHS")

    if "ModalReconstruction" in family or "VolumeIntegral" in family:
        modal = re.findall(r"dg_state_(\w+)_(\d+) := (\S+)", s)
        test(modal and {v for v, _, _ in modal} == set(state))
        test(all(t == "U." + v for v, i, t in modal if i == "0"))
        active = [(v, i, t) for v, i, t in modal if i != "0" and t != "0"]
        if "ModalReconstruction" in family:
            if family.endswith("Consistent"):
                test(not active and flat.count(" = U.") == count)
                return result("restricted", "constant modal input")
            test(len(active) == count and len({i for _, i, _ in active}) == 1)
            test({t for _, _, t in active} == {"D"} and {v for v, _, _ in active} == set(state))
            if "_1d_dg_p1." in path:
                return result("direct", "1D P1 face formula")
            return result("restricted", "one shared modal slope")
        test(not active)
        if family == "VolumeIntegralConsistent":
            test(all(f".dg_volume_integral_{v}_0) = 0" in flat for v in state))
            rhs = re.findall(r"^    dg_volume_integral_\w+_0 := (.*?)(?=\n    dg_volume_integral_|\n  \})",
                             output("VolumeIntegral"), re.M | re.S)
            test(len(rhs) == count)
            if all(v.strip() == "0" for v in rhs):
                return result("direct", "literal zero mode")
            test(all(all("* 0" in " ".join(term.split()) for term in v.split("+")) for v in rhs))
            return result("direct", "zero factor in every term")
        test(family == "VolumeIntegralLinearityPreservation")
        factor = 2 if "_1d_dg_" in path else 4
        test(all(f"= {factor} * ({d}FluxExprs C P U).flux_{v}" in flat for v in state))
        return result("restricted", f"constant input vs {factor} times flux")

    if family == "WaveConsistency":
        test(all(f"(({d}WaveFamilyExprs C C U U P).wave{j}.wave_{v}) = 0" in flat
                 for v in state for j in (1, 2)))
        return result("restricted", "equal states and coordinates")
    if family in ("LeftFluctuationsConsistent", "RightFluctuationsConsistent"):
        side, op = ("Left", "min") if family.startswith("Left") else ("Right", "max")
        test(flat.count(f"{d}{side}FluctuationExprs C C U U P") == count)
        same(output(side + "Fluctuation"), "{" + " ".join(
            f"fluctuation_{v} := " + " + ".join(
                f"(({d}WaveFamilyExprs CL CR UL UR P).wave{i}.wave_{v} * "
                f"({op} ({d}SpeedFamilyExprs CL CR UL UR P).speed{i} 0))"
                for i in (1, 2)) for v in state) + "}")
        return result("restricted", "corollary of zero waves")
    if family == "WaveJumpCondition":
        same(output("StateJump").split("{")[-1], " ".join(
            f"jump_{v} := {v}_R - {v}_L" for v in state) + "}")
        same(output("WaveSum"), "{" + " ".join(
            f"wave_sum_{v} := ({d}WaveFamilyExprs CL CR UL UR P).wave1.wave_{v} + "
            f"({d}WaveFamilyExprs CL CR UL UR P).wave2.wave_{v}" for v in state) + "}")
        test(all(f"({d}StateJumpExprs UL UR).jump_{v} = ({d}WaveSumExprs CL CR UL UR P).wave_sum_{v}" in flat
                 for v in state))
        return result("general", "two waves sum to state jump")
    if family == "FluxConservative":
        pre, outputs = output("SpeedFamily").split("{")
        sl, sr = re.search(r"speed1 := (.*?)\s+speed2 := (.*?)\s+}", outputs, re.S).groups()
        guard = f"(SpeedGapNondegenerate : ({pre}({sr} - {sl} ≠ 0)))"
        prefix = (f"theorem {name} (CL : Coordinates) (CR : Coordinates) "
                  f"(UL : State) (UR : State) (P : Parameters) {guard} : ")
        same(s, prefix + " ∧ ".join(
            f"(({d}FluxJumpExprs CL CR UL UR P).flux_jump_{v} = "
            f"({d}FluctuationSumExprs CL CR UL UR P).fluctuation_sum_{v})" for v in state))
        same(output("FluxJump"), "{" + " ".join(
            f"flux_jump_{v} := ({d}FluxExprs CR P UR).flux_{v} - ({d}FluxExprs CL P UL).flux_{v}"
            for v in state) + "}")
        same(output("FluctuationSum"), "{" + " ".join(
            f"fluctuation_sum_{v} := ({d}LeftFluctuationExprs CL CR UL UR P).fluctuation_{v} + "
            f"({d}RightFluctuationExprs CL CR UL UR P).fluctuation_{v}" for v in state) + "}")
        return result("general", "flux jump for nonzero speed gap")

    if family == "ReconstructionSymmetric":
        test(f"{d}LeftReconstructionExprs CL C CR UL U UR P" in flat)
        test(f"{d}RightReconstructionExprs CR C CL UR U UL P" in flat)
        return result("general", "reverse neighboring states and coordinates")
    if family in ("LeftReconstructionConsistent", "RightReconstructionConsistent"):
        test(flat.count("ReconstructionExprs C C C U U U P") == count)
        return result("restricted", "constant three-cell stencil")
    if family in ("LeftReconstructionLinearityPreservation", "RightReconstructionLinearityPreservation"):
        test(all(f"{v} := U.{v} - D" in flat and f"{v} := U.{v} + D" in flat for v in state))
        test(flat.count("((1 / 2 : Real) * D)") == count)
        return result("restricted", "shared three-cell slope")
    if family == "InterfaceStateConsistent":
        test("InterfaceStateExprs C C U U P" in flat)
        return result("restricted", "equal interface values")
    if family == "InterfaceStateSymmetric":
        test(f"{d}InterfaceStateExprs C_L{d} C_R{d} U_L{d} U_R{d} P" in flat)
        test(f"{d}InterfaceStateExprs C_R{d} C_L{d} U_R{d} U_L{d} P" in flat)
        return result("general", "swap both interface inputs")
    if family in ("InterfaceGradientConsistency", "InterfaceGradientAntisymmetric"):
        for term in flat.split("∧"):
            calls = re.findall(d + r"InterfaceGradientExprs ([^()]+)\)", term)
            if family.endswith("Consistency"):
                test(len(calls) == 1)
                vals = [v for v in calls[0].split() if v.startswith("U")]
                test(vals and vals[::2] == vals[1::2])
            else:
                test(len(calls) == 2)
                a, b = (args.split() for args in calls)
                test([v for v in a if v.startswith("C")] == [v for v in b if v.startswith("C")])
                left, right = ([v for v in args if v.startswith("U")] for args in (a, b))
                test(left and left[::2] == right[1::2] and left[1::2] == right[::2])
    if family == "InterfaceGradientConsistency":
        test("InterfaceGradientExprs" in flat and all("= 0" in t for t in flat.split("∧")))
        return result("restricted", "paired equal gradient inputs")
    if family == "InterfaceGradientAntisymmetric":
        test("InterfaceGradientExprs" in flat and all("= -" in t for t in flat.split("∧")))
        return result("general", "reverse values at fixed coordinates")
    raise ValueError(ctx)


def analyze(item):
    repo, path, data = item
    record = RESULTS[repo, path]
    text = data.decode()
    names = declarations(data)
    excluded = set(record["extra"])
    require(not record["missing"] and excluded <= names.keys(), path)
    require(sum(k == "theorem" for k, _ in names.values()) == record["theorems"], path)
    defs = {b.split()[2]: body_of(b) for b in blocks(text) if b.startswith("noncomputable def ")}
    by_line = {n: q for q, (kind, n) in names.items() if kind == "theorem"}
    local_names = {q.split(".")[-1]: (q, n) for n, q in by_line.items()}
    require(len(local_names) == len(by_line), path)
    state = fields(text, "State")
    rows = {}
    for b in blocks(text):
        if not b.startswith("theorem "):
            continue
        name = b.split()[1]
        qualified, line = local_names[name]
        if qualified in excluded:
            continue
        s = statement(b)
        group, family, reason = classify(repo, path, name, s, defs, state)
        last = line + s.count("\n")
        url = f"https://github.com/lanyonai/{repo}/blob/{REVISIONS[repo]}/{path}#L{line}-L{last}"
        rows[name] = (group, family, reason, repo, path, qualified, url)
    require(len(rows) == record["theorems"] - len(excluded), path)
    return rows


def sources(clones, repo=None):
    with tempfile.TemporaryDirectory() as directory:
        found = [item for r in ([repo] if repo else REVISIONS) for item in files(r, Path(directory), clones)]
    require({(r, p) for r, p, _ in found} == {k for k in RESULTS if not repo or k[0] == repo}, "file inventory")
    return found


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--clones", type=Path)
    p.add_argument("--repo", choices=REVISIONS)
    p.add_argument("--write", action="store_true", help="Regenerate the published index")
    args = p.parse_args()
    batch = sources(args.clones, args.repo)
    rows = [row for item in batch for row in analyze(item).values()]
    lemma_texts = {}
    for repo, path, data in batch:
        lemmas = [b for b in blocks(data.decode()) if b.startswith("lemma ")]
        require(len(lemmas) == RESULTS[repo, path]["lemmas"] == 2, path)
        require({b.split()[1] for b in lemmas} == {"two_wave_flux_jump", "Rinv_sym_gap"}, path)
        for b in lemmas:
            prior = lemma_texts.setdefault(b.split()[1], compact(b))
            require(compact(b) == prior, (path, "different helper lemma"))
    for repo in ([args.repo] if args.repo else REVISIONS):
        buf = io.StringIO()
        writer = csv.writer(buf, delimiter="\t", lineterminator="\n")
        writer.writerow(["group", "family", "evidence", "repository", "path", "declaration", "source"])
        writer.writerows(row for row in rows if row[3] == repo)
        path = HERE / (repo + ".tsv")
        if args.write:
            path.write_text(buf.getvalue(), encoding="utf-8")
        else:
            require(path.read_text(encoding="utf-8") == buf.getvalue(), f"index differs for {repo}")
    print(f"{len(rows)} theorem declarations with {len({(row[3], row[5]) for row in rows})} distinct repository/name pairs")
    print(f"Two helper lemmas each recur unchanged in {len(batch)} files, ignoring whitespace")
    for col in (0, 2):
        for label, count in sorted(Counter(row[col] for row in rows).items()):
            print(f"{count:4}  {label}")


if __name__ == "__main__":
    main()
