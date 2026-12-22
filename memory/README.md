# Daily logs

One file per session topic: `YYYY-MM-DD--topic.md` (for example
`2026-01-05--login-rate-limit.md`). The date alone is not enough:
several sessions may run on the same day, in parallel worktrees, and
a single `YYYY-MM-DD.md` per day makes them overwrite each other.
Date plus a short topic slug keeps parallel writers out of each
other's files.

Raw layer: what happened, what was decided, what is still open. The
SV appends during the session and at `/wrap`.

Friction -- the small repeated annoyances of operating this system
-- is logged where it happens, tagged at writing time with where
the fix belongs:

- `[friction: constraints]` -- belongs in the table in
  `docs/environment-limits.md`
- `[friction: procedure]` -- belongs in a command or a doc's steps
- `[friction: rule-conflict]` -- two standing rules disagree; a
  decision, not an edit

Tagging at the moment of writing is what keeps the weekly triage
cheap: an untagged pile of dozens of friction notes is a second
job, and in practice it stops being read.

Once a week, `/curate` promotes durable facts from these logs into
`../MEMORY.md` and marks the promoted lines. Logs are never deleted;
MEMORY.md is the index of what mattered.
