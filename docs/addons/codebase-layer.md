# Add-on: a layer for growing target codebases

Optional, and separate from the SV's core. Delegation works better
when the target repository is legible to a worker: dependencies
pinned, operations declared, tests wired into CI. This add-on is a
small set of tools for raising a repository's legibility, one
repository at a time, driven by the SV but living outside the
delegation loop.

Three layers:

- **Assess** -- `repo-assess.py` (a starting point in this
  directory): reads a repository without writing anything to it,
  estimates its stage, and prints the evidence for the estimate.
- **Tidy and verify** -- skills and scripts a worker uses *inside*
  the target repository. These belong to that repository once
  adopted, not to the SV.
- **Operate** -- the stage table below, and the brief conventions
  that use it.

## The stage table

Two axes. The harness axis is mechanical and assessable; the
context axis is about what a worker is told, and pays off at every
stage, so it is tidied early regardless of the harness stage.

Harness:

- **H0** No handholds: no lockfile, no declared operations.
- **H1** Dependencies pinned (lockfile present and current).
- **H2** Operations declared (see verbs, below).
- **H3** CI builds.
- **H4** CI runs the tests.
- **H5** CI covers the main user flows end to end.

Context: does the repository carry an explanation a worker can use
-- its CLAUDE.md or equivalent, architecture notes, the declared
operations? Assessed as present / partial / absent, from files,
not from asking anyone.

Estimates are made from file presence and the strings in CI
configuration, and the assessor prints its evidence next to each
stage claim. An estimate without evidence is a guess; do not file
it as a stage.

## Declared operations (verbs)

A repository declares its entry points in `.claude/verbs.json`:

```json
{
  "build": "npm run build",
  "test": "npm test",
  "lint": "npm run lint"
}
```

(See `verbs.example.json` in this directory.) With verbs declared,
a brief's acceptance criteria can say "the declared operations
pass" instead of repeating commands that drift -- this is the H2
step, and `/delegate`'s premise check looks for the file.

## Adoption rules

- **One tool at a time.** Bring a tool into one target repository,
  use it there, and only then consider the next repository. Tools
  with no repository waiting for them are not moved.
- **Urgent spot fixes bypass the SV.** A small, urgent fix is done
  by starting an agent directly in the target repository. That is
  outside SV management, and the launch location is what says so --
  the SV does not file tickets for work it did not delegate.
