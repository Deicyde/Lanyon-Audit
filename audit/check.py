"""Check all Lean declarations in the pinned Lanyon releases, one file per process."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import tempfile

REVISIONS = json.loads(Path(__file__).with_name("revisions.json").read_text())
STANDARD = {"propext", "Classical.choice", "Quot.sound"}
AXIOMS = re.compile(r"'([^']+)' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)")


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args])


def files(repo, directory, clones):
    """Read Git objects, including every .lean file in the pinned tree."""
    rev = REVISIONS[repo]
    root = (clones or directory) / repo
    if not clones:
        root.mkdir()
        git(root, "init", "-q")
        git(root, "fetch", "-q", "--no-tags", "--depth=1",
            f"https://github.com/lanyonai/{repo}.git", rev)
    tree = git(root, "ls-tree", "-r", "--name-only", rev).decode().splitlines()
    for path in tree:
        if path.endswith(".lean"):
            yield repo, path, git(root, "show", f"{rev}:{path}")


def declarations(source):
    """The pinned files use named namespaces and one declaration per header."""
    stack, found = [], {}
    for line, text in enumerate(source.decode().splitlines(), 1):
        words = text.split()
        if not words:
            continue
        if words[0] == "namespace":
            stack.append(words[1])
        elif words[0] == "end":
            if stack.pop() != words[1]:
                raise ValueError(text)
        elif words[0] in ("theorem", "lemma"):
            name = ".".join(stack + [words[1]])
            if name in found:
                raise ValueError(name)
            found[name] = (words[0], line)
    if stack or not found:
        raise ValueError("Unexpected source layout")
    return found


def check(item):
    repo, path, data = item
    names = declarations(data)
    # Append queries only after the complete upstream source, including all proofs.
    queries = "".join(f"#print axioms {name}\n" for name in names)
    with tempfile.TemporaryDirectory() as work:
        src = Path(work) / Path(path).name
        src.write_bytes(data + b"\n" + queries.encode())
        run = subprocess.run(
            ["lean", "-j2", "-s65536", "-DmaxRecDepth=8000", "-R", work, str(src)],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, timeout=900,
        )
    deps = {name: set(filter(None, map(str.strip, (used or "").split(","))))
            for name, used in AXIOMS.findall(run.stdout)}
    missing = sorted(names.keys() - deps.keys())
    extra = {name: sorted(deps[name] - STANDARD)
             for name in names.keys() & deps.keys() if deps[name] - STANDARD}
    result = dict(repo=repo, path=path,
                  theorems=sum(kind == "theorem" for kind, _ in names.values()),
                  lemmas=sum(kind == "lemma" for kind, _ in names.values()),
                  exit=run.returncode, missing=missing, extra=dict(sorted(extra.items())))
    diagnostics = ""
    if run.returncode or missing or extra:
        diagnostics = AXIOMS.sub("", run.stdout).strip()
    return result, diagnostics


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", choices=REVISIONS)
    parser.add_argument("--clones", type=Path, help="Parent directory of existing Git clones")
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--inventory", action="store_true", help="Parse the sources without Lean")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        sources = [item for repo in ([args.repo] if args.repo else REVISIONS)
                   for item in files(repo, Path(tmp), args.clones)]
    if not sources:
        raise SystemExit("No Lean files found")
    if args.inventory:
        print(len(sources), "files,", sum(len(declarations(s[2])) for s in sources), "declarations")
        return
    print(subprocess.check_output(["lean", "--version"], text=True).strip(), flush=True)
    bad = 0
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for result, diagnostics in pool.map(check, sources):
            print("RESULT " + json.dumps(result, separators=(",", ":")), flush=True)
            if diagnostics:
                print(diagnostics, flush=True)
            bad += bool(result["exit"] or result["missing"] or result["extra"])
    # This is a measurement. Upstream failures are findings, not runner failures.
    print(f"Checked {len(sources)} files. {bad} need review.")


if __name__ == "__main__":
    main()
