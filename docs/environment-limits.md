# Environment limits -- the constraints table

Every environment stops the SV somewhere: a sandbox, an organization
policy, a hook, a permission prompt. The failure mode to avoid is not
the stop itself; it is misreading the stop. A blocked route gets
recorded as "refused", the SV stops trying legitimate routes, or --
worse -- it routes around a control that was meant to hold.

Keep a table of what stopped you, what kind of stop it was, and which
route passed instead. Filling it in is part of the first week of
setup, not an afterthought (see the Quickstart in README.md).

## The three classes

Classify every stop into exactly one of these:

1. **Organization control** -- a deliberate rule of your organization
   or of the tooling it manages. Do not route around it. Stop, and if
   the work matters, ask the user through the normal channels.
2. **Default protection** -- a generic safeguard that has a legitimate
   alternative route (a dedicated tool, an approved flag, a different
   directory that is meant to be writable). Try exactly one legitimate
   alternative, then record which route passed.
3. **Unknown** -- you cannot tell which of the above it is. Do not
   guess your way forward. Report the error verbatim and stop.

One failed route never proves a refusal. Record a stop as a refusal
only when the class is known.

## The table

One row per operation you have actually tried. Record what passed,
not only what failed -- the passing route is the part a future session
needs.

| Operation | Stopped by | Class | Route that passed | Checked | Notes |
|---|---|---|---|---|---|
| Write a source file via a shell heredoc | Shell hook inspecting command strings | Default protection | Write/Edit tools (the hook checks the destination path, not the content) | 2026-01-05 | Content goes through the dedicated tools; the shell is for running commands |
| Read `.env` in the SV repository | Organization rule: agents must not read it | Organization control | None. Settings the SV needs live in `agents.properties` instead (see `docs/exchange-dir.md`) | 2026-01-05 | Splitting the file is the legitimate route; reading `.env` is not |
| Start a worker with an extra launcher flag | Managed settings forbidding sideloaded flags | Organization control | Worker runs without the flag; scripts it needs are called by absolute path from the SV checkout | 2026-01-06 | Check this table before changing any worker launch option |
| Tool caches under the home directory | Home is read-only in the sandbox (EROFS) | Default protection | Point the tool's cache/data variables at a temp directory | 2026-01-06 | Applies to package managers, version managers, site generators |
| Outbound network call to an unlisted host | Sandbox network allowlist | Default protection | Add the one host you need to the allowlist; wildcards were rejected by the approval flow | 2026-01-07 | One host at a time, named exactly |

## Which tool is inspected on which path

Stops are often per-route, not per-operation. Two routes to the same
result can be inspected differently:

- Shell hooks may inspect the *words inside the command string*.
  Writing file content through heredocs or in-place editors puts your
  content in front of that inspection.
- Write/Edit hooks typically inspect the *destination path* only.

So the standing rule: **write content (source, tests, documents) with
the dedicated file tools; use the shell to run commands.** If a file
tool is stopped too, stop and report -- do not rephrase the content to
slip past a check.

## When to consult this table

- Before retrying anything that just failed.
- Before changing a worker launch option, a permission setting, or a
  script's way of calling a tool.
- At `/curate`: rows whose "route that passed" no longer works get
  re-checked and re-dated.
