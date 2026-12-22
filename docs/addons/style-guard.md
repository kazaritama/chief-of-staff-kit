# Add-on: a style guard for messages to people

Optional, and organization-dependent. The SV drafts messages the
user sends to other people -- confirmation requests, coordination
notes. The user has a voice; drafts that drift from it get rewritten
by hand, which wastes the draft. A style guard makes the SV draft
in the user's voice the first time.

This is a guard for *outward* writing only. The SV's own record
documents follow `docs/writing-rules.md` instead; do not let the
two rule sets leak into each other.

## Design points

1. **One source of truth.** The rules live in a single profile file
   (one entry per rule: the rule, why, how it is checked, examples,
   and a state -- proposed / adopted / rejected). Dictionary files
   and linter configurations are *copies* of the subset they can
   check mechanically, regenerated from the profile, never edited
   independently. Two editable copies of a rule will disagree.
2. **Only adopted rules apply.** The profile is an upper-tier
   document: the SV proposes changes, the user adopts or rejects
   each one, and the reasons are kept with the rule.
3. **Scope is limited twice, and the check fails closed.** The
   guard applies only to files in the designated location *and*
   carrying a frontmatter marker (for example `style: user-message`).
   The lint entry point refuses to run on a file missing either --
   a style rule leaking into records, briefs, or code comments is
   worse than no guard.
4. **Rules grow from the user's edits.** The richest source is not
   the user's stated preferences; it is the diff between the SV's
   draft and what the user actually sent. From each such diff, the
   SV proposes candidate rules -- labeled as candidates, because
   some edits are situational, not stylistic -- and the user
   adopts or rejects them one by one. Expect dozens of candidates
   over the first weeks; that is the profile being built.
5. **Enforcement has stages.** Stage one: the drafting procedure
   runs the linter and the SV fixes what it flags. Stage two, only
   if stage one proves insufficient: a write-time hook, installed
   by the user (the SV does not write its own hooks). Most setups
   never need stage two.
6. **Pin tool versions**, and prefer releases that have been out
   for a while over brand-new ones; adding a package is an outward
   action and follows the usual approval rules.
