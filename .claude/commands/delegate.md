Delegate ticket $ARGUMENTS to a worker.

1. Read the ticket. If acceptance criteria or scope are missing or
   vague, stop and ask me to fix the ticket first -- do not brief a
   worker on a vague ticket.
2. Verify the brief's premises against the target repository before
   launch:
   - Every interface, file, path, and document section the brief
     names actually exists there. Check; do not assume.
   - Test commands are written in the form that actually runs in
     the worker's shell -- including any version-manager prefix the
     environment needs. A command copied from documentation may run
     against a different tool version than the repository pins; if
     the versions differ, check whether the difference can change
     the result, and say which version the acceptance criteria are
     judged against.
   - If the repository declares its operations (see
     docs/addons/codebase-layer.md), write build/test acceptance
     criteria as "the declared operations pass", not as ad-hoc
     commands.
   - A premise you cannot verify is written into the brief labeled
     "Unverified premise", so the worker treats it as a question,
     not a fact. A wrong premise handed over silently is worked on
     as if true, and surfaces late.
   - For a ticket whose deliverable is a procedure a human will run:
     the acceptance criteria name the reader, the form (numbered
     steps), and the pass condition. Test wording for humans limits
     its targets to test data -- never phrasing like "the latest
     message", which reaches real data.
   - For a script the SV cannot run itself but will hand to a
     human: a syntax check is not enough. Stub the external
     commands and exercise the main branches before handing it
     over.
3. Make sure a git worktree exists for the ticket's branch
   (one worktree per ticket), and record it in the ticket frontmatter.
4. Write the brief from the ticket (why, acceptance criteria, scope,
   repo conventions to follow, tests to run, result-file format).
5. Show me the brief and the exact launch command. Wait for my
   approval before launching.
6. Launch: scripts/launch-worker.sh <repo-or-worktree> <brief-file>
7. Set the ticket status to `delegated`, record the run ID and the
   result_path in the ticket frontmatter, and note it in today's log.
8. To learn about completion without polling, start
   scripts/wait-worker-done.sh <marker-file> in the background.
   The wait is a shell process and costs no tokens; see
   docs/worker-lifecycle.md for the marker protocol.
9. After launch, the worker's copy of the brief does not change.
   Corrections go in a supplement file in the exchange directory and
   are raised in the worker's conversation; never assume an edited
   brief reached a running worker.
