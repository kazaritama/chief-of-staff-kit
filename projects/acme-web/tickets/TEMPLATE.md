---
id: T-000
title:
status: proposed   # proposed | briefed | delegated | in-review | done | dropped
project:
parent:
depends_on:
repo:
branch:
worktree:
result_path:
run_id:
decisions:
refs:
created:
---

(Frontmatter holds the relations, by record ID: parent, depends_on,
decisions, refs. In the body, refer to other records with relative
Markdown links -- they render everywhere. Do not rely on a site
generator to auto-link plain-text IDs; scripts/check-records.py
warns about unlinked mentions.)

# T-000: <title>

## Why

(Problem and background. Link the decision record or STATUS section
that motivates this ticket.)

## Acceptance criteria

- [ ] (Observable, testable conditions. A worker result is judged
      against exactly these.)

## Scope

- In: 
- Out: (Explicitly excluded work. Workers must not wander.)

## Brief for the worker

(Context the worker cannot infer from the repository: constraints,
prior decisions, files to read first, commands to run for tests.)

## Result (filled by the SV from the worker's result file)

- Summary:
- Tests:
- Open questions:
- Follow-ups filed:
