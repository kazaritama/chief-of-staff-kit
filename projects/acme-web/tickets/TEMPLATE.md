---
id: T-000
title:
status: proposed   # proposed | briefed | delegated | in-review | done | on-hold | dropped | withdrawn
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
due:
waiting_on:
next_check:
next_action:
created:
---

(Dates and waits live in the frontmatter above, never only in the
body: due, waiting_on, next_check, next_action are what
scripts/check-due.sh and /standup read. `next_check: none` is a
value, not an omission -- it means "a wait that must not be
re-asked"; a blank next_check means "a wait with no check date" and
will keep surfacing. On hold: set status to on-hold, write
next_action as "Resume when: ...", and empty due, next_check, and
waiting_on; on-hold tickets are excluded from due checks and from
the work-in-progress count, and are reviewed at /curate. Dropped
means decided against; withdrawn means the requester retracted the
request -- the distinction is why the ticket closed.)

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
