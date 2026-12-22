# The exchange directory

Briefs and result files do not belong inside the target repository.
The original layout put a worker's result file next to the brief in
the target repo's working area, and that breaks in practice:

- A worktree is deleted when its ticket is done; results inside it
  disappear with it, or are swept into a pull request they do not
  belong to.
- After the pull request merges, the branch is gone and the result
  file with it -- exactly when the SV wants to file the outcome.

So: **one exchange directory, owned by no repository**, where the SV
and its workers hand files to each other.

## Layout

```
<exchange-dir>/
  <ticket-id>/            lowercase, e.g. t-001
    brief.md              the brief as launched (the worker's copy)
    brief.result.md       the worker's result file
    supplement-1.md       corrections sent after launch, if any
```

- Name files by ticket ID so a brief, its result, and its supplements
  are findable without an index.
- The directory must be inside the set of paths your sandbox lets
  agents write. Check `docs/environment-limits.md` before choosing.
- Deleting a target repository, a worktree, or a branch must never
  delete an exchange file. If it can, the directory is in the wrong
  place.

## Configuration: `agents.properties`

The SV needs a small amount of operational configuration that every
session (and every worker launch) must read the same way: above all,
where the exchange directory is.

Do **not** put this in `.env`. In many organizations `.env` is --
correctly -- a file agents must not read, because it holds secrets.
Routing around that rule is the wrong move (it is an organization
control; see `docs/environment-limits.md`). Instead, split the
files by audience:

- `.env` -- secrets. Agents never read it. Humans and deployment
  tooling do.
- `agents.properties` -- non-secret operational settings that agents
  are expected to read and hand to each other. Same `KEY=value`
  format, kept at the root of the SV repository, git-ignored (it
  contains machine-local paths). `agents.properties.example` is the
  committed template.

Rules for `agents.properties`:

- Paths and similarly non-sensitive operational settings only.
  If a value would be a problem when read aloud in a meeting, it
  does not belong here.
- `scripts/launch-worker.sh` reads it and embeds the *resolved
  absolute* exchange path into the worker's instructions, so the
  worker never has to guess or resolve it itself.
- The ticket frontmatter records the result path that was actually
  used (`result_path:`), so the SV can find the result even if the
  configuration changes later.
