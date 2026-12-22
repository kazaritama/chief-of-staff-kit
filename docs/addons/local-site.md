# Add-on: a local site for reading the records

Optional. The SV's records are plain Markdown, and past a few dozen
tickets and decision records, browsing them as files gets slow for
the *human*. A local static site -- generated from the same files,
served on localhost -- gives the user linked, searchable reading
without changing where anything lives.

This add-on is design points, not a configuration. Generator choice
is yours; the points below are the ones that turned out to matter,
and they hold for any generator.

## Design points

1. **Never move the records.** The generator reads the record
   directories where they are (a mount/include mechanism), it does
   not import or copy them into a content tree. Two copies of the
   truth is the failure this whole kit exists to avoid.
2. **Exclude by construction.** Only the named record locations are
   mounted: root documents, `projects/`, `decisions/`, `docs/`,
   `memory/`, `inbox/`. The git-ignored working areas, the exchange
   directory, and `private/` are never mounted -- not filtered out
   afterwards, never read at all.
3. **Links are the records' own.** Because bodies reference records
   with relative Markdown links (see `scripts/check-records.py`),
   the site needs no auto-linking magic; a generator change does
   not break references. Reverse indexes (which tickets cite this
   decision) are built from frontmatter IDs at generation time.
4. **Pin the generator's version** with your version manager, and
   let a human install it. Launch scripts do not install tooling;
   when the generator is missing, they print the install step and
   stop.
5. **Localhost only, started by the user.** The SV verifies with a
   build, or with a single command that starts, probes, and stops
   the server -- sandbox networking usually cannot reach a server
   the SV started anyway.
6. **`private/` gets its own site, or none.** If the user wants the
   private notes readable the same way, that is a separate site on
   a separate port with a separate output directory, and with raw
   HTML rendering disabled -- documents copied in from outside can
   carry scripts, and a browser would run them.

## Live status export (optional, pairs with the site)

A small exporter can write a JSON snapshot -- worker run states
(from the completion markers), worktrees (branch, uncommitted
count, ahead-of-main count, locked), and open tickets (read from
the integration branch via `git cat-file`, without a checkout) --
for the site's home page to display.

Two rules keep it honest:

- **No daemon, no polling.** Export happens on exactly two
  triggers: the user starting the site, and a `post-merge` git
  hook the user enables once. Between triggers the snapshot is
  stale and is labeled with its export time.
- **Bodies are not read.** The exporter reads marker files and
  frontmatter only -- never brief or result bodies. It is a status
  board, not a second reader of the work.

Known wart: after a rerun of the same ticket, an old run's
`stopped` marker can linger as "needs attention" even though the
newer run completed. Fold older stops for a ticket when its latest
run is `completed`.
