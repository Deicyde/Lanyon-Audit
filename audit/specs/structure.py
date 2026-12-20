"""Check the field counts and every time-step expression in all 92 specifications."""
import argparse
from collections import Counter
from pathlib import Path

from source import specs
from run import ALL


def require(condition, context):
    if not condition:
        raise ValueError(context)


def rk3(field):
    def step(i):
        name = field + str(i)
        return ["+", name, ["*", "dt", name + "_rhs"]]
    return [step(0),
            ["+", ["*", .75, field+"0"], ["*", .25, step(1)]],
            ["+", ["*", ["/", 1, 3], field+"0"], ["*", ["/", 2, 3], step(2)]]]


def examine(stem, blocks, omissions):
    model, solver = blocks[:2]
    fields, axes = model["state"], model["coordinates"]
    n = len(fields)
    for key in ("sources", "source-speeds"):
        if len(model[key]) != n:
            omissions.append((stem, key, len(model[key]), n))
    for key in ("fluxes", "diffusive-fluxes", "wavespeeds"):
        require(len(model[key]) == len(axes), (stem, key))
        for row in model[key]:
            if len(row) != n:
                omissions.append((stem, key, len(row), n))
    for key in ("waves", "speeds"):
        require(len(solver[key]) == len(axes), (stem, key))
        for row in solver[key]:
            require(len(row) == 2, (stem, key))
            if key == "waves":
                require(all(len(w) == n for w in row), (stem, key, n))
    rk, = (b for b in blocks if "stages" in b)
    require(len(rk["stages"]) == len(axes), stem)
    expected = [list(row) for row in zip(*(rk3(f) for f in fields))]
    for axis, stages in zip(axes+["source"], rk["stages"]+[rk["source-stages"]]):
        require(stages == expected, (stem, axis, "SSP-RK3"))
    return (len(axes) + 1) * 3 * n


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--clones", required=True, type=Path)
    args = ap.parse_args()
    count = entries = 0
    omissions = []
    for repo in ALL:
        models = specs(repo, args.clones)
        rows = sum(examine(stem, blocks, omissions) for stem, blocks in models.items())
        count += len(models)
        entries += rows
        print(f"{repo}: {len(models)} files, {rows} component updates match SSP-RK3")
    expected = [("ideal_mhd_2d"+suffix, "source-speeds", 7, 8)
                for suffix in ("", "_dg_p1", "_dg_p2")]
    expected += [("hyperbolic_maxwell_2d", "diffusive-fluxes", 7, 8)] * 2
    require(Counter(omissions) == Counter(expected), omissions)
    require((count, entries) == (92, 2847), (count, entries))
    print("92 specifications. Five short rows in four files:", omissions)


if __name__ == "__main__":
    main()
