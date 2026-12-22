# Add-on: external issue trackers -- who holds the truth

Optional. Most teams already track work somewhere: a team issue
tracker, a board, a spreadsheet. The SV's tickets then coexist with
an external system, and the recurring failure is quiet divergence:
two records of the same work, updated on different days, with no
rule for which one wins.

So, per project, choose one of three patterns and write the choice
in `projects/registry.md` (the "Source of truth" column). Not
choosing is also a choice -- the worst one.

## The three patterns

1. **SV is canonical; the external system is a mirror for people.**
   The SV files first. The mirror issue exists so the team can see
   the work in its usual tool; a human creates and updates it. The
   ticket's summary section is written to be copied into the
   mirror as-is. On any disagreement, the SV's record wins.

2. **External is canonical for commitments; SV is canonical for
   content.** The team's promises -- deadlines, owners -- are
   watched in the external system, so the project follows it for
   those fields. The working content (briefs, results, analysis)
   is newer and fuller in the SV's records, so on a content
   disagreement the user carries the SV's version into the external
   system. A field that is blank in the SV and filled externally is
   not a disagreement: copy the external value in.

3. **External is canonical; SV tickets are a separate working
   layer.** The external issue is the record; the SV ticket holds
   only what delegation needs and links the issue. Nothing in the
   SV pretends to be the team's truth.

Pattern 1 suits SV-first projects, pattern 3 suits projects the
team already runs tightly elsewhere, pattern 2 is the common
middle. What matters is that the registry says which, per project,
before the first divergence -- not after.

## Masked exports (when the SV reads external data)

The SV does not connect to the external system. If its data is
needed, the user exports it with the SV's scripts, masks it, reads
the result with their own eyes, and only then places it where the
SV reads. Points that matter:

- Export few fields. Descriptions and comments stay out unless the
  task truly needs them; they are where personal data concentrates.
- Mask in two passes: a mapping table for known names and IDs,
  then heuristics for what the table missed. Masked values become
  category labels (for example `[PERSON?]`, `[ORG?]`).
- People become pseudonyms computed with a key kept outside every
  location the SV can read -- stable across weeks, so work can be
  followed per person without a name ever appearing.
- The mapping table and the key never live anywhere the SV reads,
  including `private/`.
- Masking is a mechanism, not a guarantee. The last check is the
  user's eyes, every time.
