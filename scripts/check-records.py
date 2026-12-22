#!/usr/bin/env python3
"""Check the structure of ticket and decision records.

Standard library only; frontmatter is read as a small YAML subset
(scalar values, comma-separated lists, [a, b] lists).

Checks:
  errors   -- missing required fields, status outside the vocabulary,
              malformed IDs, Markdown links whose target does not
              exist, ID references (refs, decisions, related,
              superseded_by, depends_on, parent) that resolve to no
              record. Errors fail the check.
  warnings -- plain-text mentions of a record ID in a body that are
              not Markdown links. Bodies link records; frontmatter
              holds relations by ID. --fix turns a warning into a
              link when the mentioned ID is a known record.

Usage:
  check-records.py            check staged record files (git)
  check-records.py --all      check every record under projects/
  check-records.py --fix      also rewrite warnings into links
                              (never rewrites files passed via
                              --exclude-snapshot; see is_snapshot)
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

TICKET_STATUS = {"proposed", "briefed", "delegated", "in-review", "done",
                 "on-hold", "dropped", "withdrawn"}
DECISION_STATUS = {"active", "partially-superseded", "superseded", "expired"}
TICKET_REQUIRED = ["id", "title", "status", "project"]
DECISION_REQUIRED = ["id", "title", "status", "date"]
ID_FIELDS = ["refs", "decisions", "related", "superseded_by", "depends_on", "parent"]

TICKET_ID = re.compile(r"^T-\d+$")
DECISION_ID = re.compile(r"^\d{4}-\d{2}-\d{2}-.+$")
LINK = re.compile(r"\[([^\]]*)\]\(([^)]+)\)")
MENTION = re.compile(r"(T-\d{3,}|\d{4}-\d{2}-\d{2}-[a-z0-9][a-z0-9-]*)")


def is_snapshot(path: Path) -> bool:
    """Files copied verbatim from another repository are snapshots:
    checked, but never rewritten by --fix."""
    return "snapshots" in path.parts


def parse_frontmatter(text: str) -> dict:
    if not text.startswith("---"):
        return {}
    end = text.find("\n---", 3)
    if end == -1:
        return {}
    fields = {}
    for line in text[3:end].splitlines():
        line = line.split("#", 1)[0].rstrip()
        m = re.match(r"^([a-z_]+):\s*(.*)$", line)
        if not m:
            continue
        key, raw = m.group(1), m.group(2).strip()
        if raw.startswith("[") and raw.endswith("]"):
            raw = raw[1:-1].strip()
        if "," in raw:
            fields[key] = [v.strip() for v in raw.split(",") if v.strip()]
        else:
            fields[key] = raw
    return fields


def as_list(value) -> list:
    if value is None or value == "":
        return []
    if isinstance(value, list):
        return value
    return [value]


def record_files() -> list:
    files = []
    for kind in ("tickets", "decisions"):
        for path in sorted(ROOT.glob(f"projects/*/{kind}/*.md")):
            if path.name in ("TEMPLATE.md", "RESULT-TEMPLATE.md"):
                continue
            files.append(path)
    return files


def staged_files() -> list:
    out = subprocess.run(
        ["git", "diff", "--cached", "--name-only", "--diff-filter=ACM"],
        cwd=ROOT, capture_output=True, text=True,
    ).stdout
    wanted = set()
    for line in out.splitlines():
        p = ROOT / line
        if p.suffix == ".md" and ("tickets" in p.parts or "decisions" in p.parts):
            if p.name not in ("TEMPLATE.md", "RESULT-TEMPLATE.md"):
                wanted.add(p)
    return sorted(wanted)


def main() -> int:
    args = sys.argv[1:]
    fix = "--fix" in args
    files = record_files() if "--all" in args else staged_files()
    if not files:
        print("check-records: no record files in scope")
        return 0

    # First pass: index every record by ID (relations may point at
    # records outside the checked set).
    index = {}
    bodies = {}
    for path in record_files():
        text = path.read_text(encoding="utf-8")
        fm = parse_frontmatter(text)
        if fm.get("id"):
            index[fm["id"]] = path
        bodies[path] = (fm, text)

    errors, warnings = [], []
    for path in files:
        if path in bodies:
            fm, text = bodies[path]
        else:
            text = path.read_text(encoding="utf-8")
            fm = parse_frontmatter(text)
        rel = path.relative_to(ROOT)
        kind = "tickets" if "tickets" in path.parts else "decisions"
        required = TICKET_REQUIRED if kind == "tickets" else DECISION_REQUIRED
        vocab = TICKET_STATUS if kind == "tickets" else DECISION_STATUS
        idpat = TICKET_ID if kind == "tickets" else DECISION_ID

        for field in required:
            if not fm.get(field):
                errors.append(f"{rel}: missing required field '{field}'")
        if fm.get("status") and fm["status"] not in vocab:
            errors.append(f"{rel}: status '{fm['status']}' not in {sorted(vocab)}")
        if fm.get("id") and not idpat.match(str(fm["id"])):
            errors.append(f"{rel}: malformed id '{fm['id']}'")

        for field in ID_FIELDS:
            for ref in as_list(fm.get(field)):
                if ref and ref not in index:
                    errors.append(f"{rel}: {field} references unknown id '{ref}'")

        body = text[text.find("\n---", 3) + 4:] if text.startswith("---") else text
        linked_spans = [m.span() for m in LINK.finditer(body)]
        for m in LINK.finditer(body):
            target = m.group(2).split("#", 1)[0]
            if not target or target.startswith(("http://", "https://", "mailto:")):
                continue
            if not (path.parent / target).exists() and not (ROOT / target).exists():
                errors.append(f"{rel}: link target does not exist: {target}")
        for m in MENTION.finditer(body):
            if any(s <= m.start() < e for s, e in linked_spans):
                continue
            if m.group(1) == fm.get("id"):
                continue
            if m.group(1) in index:
                warnings.append((path, m.group(1)))
                print(f"warning: {rel}: mention '{m.group(1)}' is not a link")

    if fix:
        by_path = {}
        for path, rid in warnings:
            by_path.setdefault(path, set()).add(rid)
        for path, rids in by_path.items():
            if is_snapshot(path):
                continue
            text = path.read_text(encoding="utf-8")
            # Rewrite the body only: frontmatter holds raw IDs and
            # values, and must never gain Markdown syntax.
            head, body = text, ""
            if text.startswith("---"):
                end = text.find("\n---", 3)
                if end != -1:
                    head, body = text[:end + 4], text[end + 4:]
            for rid in rids:
                target = index[rid].relative_to(ROOT)
                body = re.sub(rf"(?<!\]\()(?<!\[)\b{re.escape(rid)}\b(?!\])",
                              f"[{rid}]({target})", body)
            path.write_text(head + body, encoding="utf-8")
            print(f"fixed: linked mentions in {path.relative_to(ROOT)}")

    for e in errors:
        print(f"error: {e}")
    print(f"check-records: {len(errors)} error(s), {len(warnings)} warning(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
