# Writing rules for documents that are read every time

Some files in this repository are read at every session start:
`CLAUDE.md`, `MEMORY.md`, each project's `STATUS.md`, and decision
records when they are consulted. These files are a budget: every
line costs context in every future session, and contradictions in
them are re-read -- and re-acted-on -- forever. They follow rules
that ordinary documents do not.

Scope: these rules apply to the always-read documents above.
Daily logs are explicitly out of scope: logs are the raw layer and
may keep history. (The style guard for messages *to people* is a
different mechanism; see `docs/addons/style-guard.md`.)

## The rules

1. **One fact, one place.** A fact lives in exactly one always-read
   document; everywhere else, link to it. When two files state the
   same fact, they will eventually disagree, and a reader cannot
   tell which copy is current.
2. **No history.** Always-read documents state what is true now.
   How it got that way belongs in daily logs and in the decision
   record that changed it. "Previously we did X, but now Y" is two
   facts; keep Y, link the record.
3. **Decision records referenced are one line plus a link.** MEMORY
   and STATUS do not restate a decision's reasoning; they carry its
   conclusion in one line and link the record.
4. **Never negate a definition downstream.** If an early section
   defines a term or a rule, a later section must not quietly
   override it ("...except when..."). Change the definition itself,
   in its one place, or state the exception inside the definition.
   A reader who stops halfway must not walk away with the wrong
   rule.

## Example (acme)

Bad -- the same fact in two places, with history, and the reasoning
restated:

> STATUS.md: "T-001 is in review. We originally planned to delegate
> reviews to the SV itself, but the 2026-01-05 decision record
> explains why a separate reviewer agent checks results against
> acceptance criteria, because the SV's context fills with repo
> detail and long tasks cannot be supervised independently..."
>
> MEMORY.md: "Reviews are done by a separate reviewer agent
> (decided 2026-01-05, after the SV-reviews experiment failed)."

Fixed -- conclusion in one line, reasoning behind the link, the
fact in one place:

> STATUS.md: "T-001 is in review."
>
> MEMORY.md: "Reviews are done by the reviewer agent --
> [2026-01-05-worker-processes](projects/acme-web/decisions/2026-01-05-worker-processes.md)."

## Checking

`/curate` includes two standing checks for these rules: the same
fact stated in more than one always-read document, and history
("previously", "originally", superseded plans) creeping into them.
