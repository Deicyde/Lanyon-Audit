"""Read selected Racket data constructors from Git. Never evaluate arbitrary Racket."""
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from check import git, REVISIONS


def parse(text):
    tokens = iter(re.findall(r'''"[^"]*"|[\[\]()'`,]|[^\s\[\]()'`,]+''', re.sub(r";.*", "", text)))

    def read(tok):
        if tok in ("(", "["):
            close = ")" if tok == "(" else "]"
            seq = []
            while (t := next(tokens)) != close:
                if t in [")", "]"]:
                    raise ValueError(t)
                seq.append(read(t))
            return seq
        if tok in ("'", "`", ","):
            return [tok, read(next(tokens))]
        if tok.startswith('"'):
            return tok[1:-1]
        if re.fullmatch(r"-?\d+(?:\.\d+)?", tok):
            return float(tok) if "." in tok else int(tok)
        return tok

    return [read(t) for t in tokens]


def expand(x, env, quoted=False):
    """Expand list/hash constructors, lexical let bindings and quasiquoted data."""
    if not isinstance(x, list):
        if quoted or not isinstance(x, str):
            return x
        return env[x]
    if quoted:
        if x and x[0] == ",":
            return expand(x[1], env)
        return [expand(i, env, True) for i in x]
    op, *args = x
    if op in ("'", "`"):
        return expand(args[0], env, True)
    if op in ("let", "let*"):
        bindings, body = args
        local = env.copy()
        for k, v in bindings:
            local[k] = expand(v, local if op == "let*" else env)
        return expand(body, local)
    if op == "list":
        return [expand(i, env) for i in args]
    if op == "hash" and len(args) % 2 == 0:
        result = {}
        for k, v in zip(args[::2], args[1::2]):
            key = expand(k, env)
            if key in result:
                raise ValueError(f"Duplicate key {key}")
            result[key] = v if key == "name" else expand(v, env)
        return result
    raise ValueError(f"Unsupported constructor {op}")


def specs(repo, clones):
    """Read model, Riemann solver, time stepping, and selected reconstruction clauses.

    The fluid and Maxwell DG generators also use procedural Racket. Skip their
    entire modal block rather than guessing its meaning. The C face tests use
    the separate, compiled upstream C implementations.
    """
    root = Path(clones) / repo
    rev = REVISIONS[repo]
    out = {}
    paths = git(root, "ls-tree", "-r", "--name-only", rev, "--", "specifications")
    for path in paths.decode().splitlines():
        if not path.endswith(".rkt"):
            continue
        src = git(root, "show", rev + ":" + path).decode().replace("#lang racket", "")
        blocks = []
        for op, name, expr in parse(src):
            if op != "define":
                raise ValueError(f"Unexpected top-level form in {path}")
            if (name.startswith(("p1-modal", "p2-modal")) and
                    repo in ("CompressibleEuler", "IdealMHD", "MaxwellEquations")):
                continue
            blocks.append(expand(expr, {}))
        out[Path(path).stem] = blocks
    return out
