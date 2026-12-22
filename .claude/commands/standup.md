Read MEMORY.md, projects/registry.md, today's file in memory/ (if it
exists), and the STATUS.md of every project marked active.

Then brief me, in this order:
0. Overdue and due for a check -- run scripts/check-due.sh and lead
   with its output: tickets past due, waits whose next_check has
   arrived, and any decision records past their `due`
1. In flight -- ticket, worker state, what it is waiting on
2. Waiting on me -- decisions only I can make, with the file to read
3. Waiting on others -- who, since when
4. Risks -- anything whose STATUS and daily log disagree
5. Records vs. reality -- for in-flight tickets, compare the ticket's
   stated state with the target repository: does the branch exist,
   is there a result file at result_path, do the completion markers
   (docs/worker-lifecycle.md) agree with the ticket? Flag where
   reality is ahead of the records -- work that happened but was
   never filed -- and where the records claim work the repository
   does not show. Light checks only; do not deep-dive here.
6. Workspace hygiene -- worktrees with uncommitted changes (in this
   repository and in the SV's own worktrees), and any worktree that
   still has the integration branch checked out. Detection only:
   report, do not clean up.

Do not start new work. This is a briefing only.
