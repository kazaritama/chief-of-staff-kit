# Operating loop

## Daily

- **Start** (`/standup` or just ask): SV reads MEMORY, registry, and
  STATUS files, and briefs: in flight / waiting on you / waiting on
  others.
- **During**: all requests go to the SV first. It either answers from
  filed context, researches, drafts a ticket, or delegates. State
  changes are filed and committed when they happen (CLAUDE.md, Hard
  rule 8); the day does not accumulate unrecorded state.
- **End** (`/wrap`): the sweep -- decisions, ticket states, STATUS,
  and the daily log are checked against the day and anything missed
  is filed. Open loops are listed explicitly.

## Per ticket

1. Ticket filed with acceptance criteria and scope (TEMPLATE.md).
2. `/delegate`: brief written, shown to you, worker launched as a
   separate process in the repo (own worktree if parallel).
3. Worker returns a result file: summary, tests, open questions.
4. Reviewer agent checks result + diff against acceptance criteria.
   The reviewer is read-only and cannot run tests; its verdict
   separates what it verified from what is merely claimed
   (see `.claude/agents/reviewer.md`).
5. Tests are executed by the worker in the target repository, and
   the raw numbers are transcribed into the result file. Where the
   worker's environment cannot run them, the SV says so in the
   ticket and the claim stays unverified until CI or a human runs
   them -- it is never silently promoted to "passed".
6. SV files the outcome into the ticket, updates STATUS, and logs it.
   Follow-ups become new proposed tickets, not silent scope growth.

## Weekly

- `/curate`: promote durable facts from daily logs to MEMORY.md;
  demote stale ones. MEMORY stays an index, not an archive.
- Review dropped/stale tickets and the registry's accuracy.

## Integration branch

Parallel sessions commit to topic branches, never directly to the
integration branch (in this kit's examples, `agent/sv`). The
integration branch is the only route into `main`. Git cannot check
out one branch in two worktrees at once, and finished sessions leave
worktrees behind holding the integration branch checked out -- so
the integration branch is advanced **without checking it out**:

1. In your session's worktree, cut the topic branch from the
   integration branch (`git switch -c agent/<topic> agent/sv`) and
   commit there.
2. At a checkpoint, merge the integration branch into the topic
   branch (`git merge agent/sv`) and resolve conflicts on the topic
   branch.
3. Advance the integration branch by fast-forward only:
   `git fetch . agent/<topic>:agent/sv`. If it is not a
   fast-forward, this fails and changes nothing; go back to step 2.
   Because this writes no working tree, it can carry commits that
   touch paths the sandbox will not let a session write directly.
4. Reverts work the same way: revert on the topic branch, then
   step 3.
5. After step 3, verify the integration branch's head equals the
   topic branch's head. Do not trust a partial read of fetch output;
   a rejection is easy to miss there.
6. `/standup` reports any worktree that still has the integration
   branch checked out, so it can be released before it blocks
   someone.

## Cleaning up worktrees

Worktrees and topic branches accumulate; finished sessions leave
them behind. Two scripts, kept apart on purpose:

- `scripts/cleanup-plan.sh` -- read-only. Sorts worktrees and topic
  branches into "safe to remove" and "needs review" (with the
  reason), and prints the commands. The integration branch is
  never a candidate.
- `scripts/reset-worktree.sh` -- the destructive half. Dry-run by
  default; with `--yes` it first backs up unmerged commits to
  `refs/backup/<branch>-<timestamp>` and evacuates uncommitted
  files outside git, then removes the worktree and its branch.

In some sandboxes `git worktree remove` fails midway no matter
what; there, cleanup stays a human job in a normal terminal, and
the plan script is what tells the human what is safe.

## Restarts are normal

End sessions freely. A new session that has read CLAUDE.md, MEMORY.md,
the registry, and the relevant STATUS files *is* the same SV. If a
restarted SV cannot reconstruct the state, the filing -- not the
session -- is what needs fixing.
