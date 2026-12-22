#!/usr/bin/env python3
"""Assess a repository's harness stage without writing to it.

Starting point for the codebase layer (see codebase-layer.md in
this directory). Copy it into your SV instance and adapt the
heuristics to your stacks; it is deliberately small.

The estimate is made from file presence and the strings in CI
configuration, and every stage claim is printed with its evidence.
No evidence, no claim.

Usage: repo-assess.py <repo-dir>
"""
import json
import sys
from pathlib import Path

LOCKFILES = ["package-lock.json", "pnpm-lock.yaml", "yarn.lock",
             "bun.lockb", "bun.lock", "Cargo.lock", "Gemfile.lock",
             "composer.lock", "poetry.lock", "uv.lock", "go.sum",
             "mix.lock", "flake.lock"]
CI_FILES = [".github/workflows", ".gitlab-ci.yml", ".circleci",
            "azure-pipelines.yml", "Jenkinsfile", ".buildkite"]


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: repo-assess.py <repo-dir>", file=sys.stderr)
        return 2
    repo = Path(sys.argv[1])
    if not repo.is_dir():
        print(f"no such directory: {repo}", file=sys.stderr)
        return 2

    evidence = []

    lock = next((n for n in LOCKFILES if (repo / n).exists()), None)
    h1 = lock is not None
    evidence.append(f"H1 dependencies pinned: {'yes' if h1 else 'no'}"
                    + (f" ({lock})" if lock else " (no lockfile found)"))

    verbs_path = repo / ".claude" / "verbs.json"
    h2 = False
    if verbs_path.exists():
        try:
            verbs = json.loads(verbs_path.read_text(encoding="utf-8"))
            h2 = isinstance(verbs, dict) and bool(verbs)
            evidence.append(f"H2 operations declared: yes ({verbs_path.relative_to(repo)}: "
                            + ", ".join(sorted(verbs)) + ")")
        except (ValueError, OSError) as e:
            evidence.append(f"H2 operations declared: unreadable verbs.json ({e})")
    else:
        evidence.append("H2 operations declared: no (no .claude/verbs.json)")

    ci_text = ""
    ci_found = []
    for rel in CI_FILES:
        p = repo / rel
        if p.is_dir():
            for f in sorted(p.glob("*.yml")) + sorted(p.glob("*.yaml")):
                ci_found.append(str(f.relative_to(repo)))
                ci_text += f.read_text(encoding="utf-8", errors="ignore")
        elif p.exists():
            ci_found.append(rel)
            ci_text += p.read_text(encoding="utf-8", errors="ignore")
    low = ci_text.lower()
    h3 = bool(ci_found)
    h4 = h3 and any(w in low for w in ("test", "spec", "pytest", "jest", "vitest"))
    h5 = h4 and any(w in low for w in ("e2e", "end-to-end", "playwright", "cypress"))
    evidence.append(f"H3 CI builds: {'yes' if h3 else 'no'}"
                    + (f" ({', '.join(ci_found)})" if ci_found else " (no CI config found)"))
    evidence.append(f"H4 CI runs tests: {'yes' if h4 else 'no'}"
                    " (test-like step named in CI config)" if h4 else
                    f"H4 CI runs tests: no")
    evidence.append(f"H5 CI covers main flows e2e: {'yes' if h5 else 'no'}"
                    " (e2e tooling named in CI config)" if h5 else
                    f"H5 CI covers main flows e2e: no")

    stage = 0
    for i, ok in enumerate([h1, h2, h3, h4, h5], start=1):
        if ok:
            stage = i
        else:
            break
    context = "absent"
    for name in ("CLAUDE.md", "AGENTS.md", "README.md"):
        if (repo / name).exists():
            context = "present" if name != "README.md" else "partial"
            if context == "present":
                break
    evidence.append(f"Context for workers: {context} "
                    "(CLAUDE.md/AGENTS.md = present, README only = partial)")

    print(f"Repository: {repo}")
    print(f"Estimated harness stage: H{stage}")
    for line in evidence:
        print(f"  - {line}")
    print("Note: stages are a ladder -- a stage counts only if every "
          "stage below it holds.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
