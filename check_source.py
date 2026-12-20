"""Check the two upstream snapshots and the two propositions refuted in Challenge.lean.

Run with Python 3.9+ from any directory. This check needs no network access.
The git blob IDs below are from lanyonai/GeneralRelativisticMaxwell at
10b264433d1c34bd6947af270109a79491fb772c.
"""
from hashlib import sha1
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BASENAME = "gr_hyperbolic_maxwell_2d_dg_p2"


def snapshot(extension, expected):
    path = ROOT / "upstream" / (BASENAME + extension)
    data = path.read_bytes()
    header = f"blob {len(data)}\0".encode()
    if sha1(header + data).hexdigest() != expected:
        raise SystemExit(f"Upstream snapshot changed: {path.name}")
    return data.decode("utf-8")


snapshot(".c", "ab688e63a4323db46dc778962d2bc1b0a9da2279")
lines = snapshot(".lean", "71eef53a086ed20ad2065065c052cd90b4fa64bd").splitlines()


def section(first, last):
    """Inclusive, one-based line numbers from the upstream file."""
    return "\n".join(lines[first - 1:last]) + "\n"


# Keep the imports and the declarations needed to evaluate both sides.
definitions = (
    section(1, 17) + "set_option maxRecDepth 8000\n"
    + section(18, 145) + "end gr_hyperbolic_maxwell_2d\n\n"
    + section(3391, 3504) + section(5374, 7069)
)


def quantify(declaration, direction):
    """Keep the exact modal state and all twelve equalities, omitting the proof."""
    header = f"theorem {direction}VolumeIntegralLinearityPreservation "
    if not declaration.startswith(header) or not declaration.endswith(" := by\n"):
        raise SystemExit("Unexpected upstream declaration")
    return declaration.removesuffix(" := by\n").replace(
        header, f"def Published{direction.upper()}Claim : Prop :=\n  ∀ ", 1,
    ).replace("(P : Parameters) :\n", "(P : Parameters),\n", 1)


challenge = (ROOT / "CHALLENGE.md").read_text(encoding="utf-8")
expected = definitions
for direction, first, last in [("x", 7374, 7498), ("y", 7523, 7647)]:
    declaration = section(first, last)
    if "```lean\n" + declaration + "```" not in challenge:
        raise SystemExit(f"The {direction} declaration in CHALLENGE.md differs from upstream")
    expected += quantify(declaration, direction) + "\n\n"
expected += "end gr_hyperbolic_maxwell_2d_p2_modal_dg\n"
if (ROOT / "LanyonStatement.lean").read_text(encoding="utf-8") != expected:
    raise SystemExit("Definitions or the quantified statements differ from upstream")

print("Both snapshots match the pinned Git blobs.")
print("CHALLENGE.md quotes both original theorem declarations.")
print("The definitions and all 24 conjuncts match the upstream Lean statements.")
