# Project registry (template)

Every repository the SV may reason about. The SV reads this at
session start. Keep it factual and org-readable.

| Project | Repository path | Purpose | Status | Source of truth | Notes |
|---|---|---|---|---|---|
| acme-web | ~/src/acme-web | Customer web app | active | SV (mirror: team board) | Pilot project for SV delegation |
| acme-api | ~/src/acme-api | Backend API | paused | External tracker | Resume after web pilot |

The "Source of truth" column records, per project, how this
workspace's tickets relate to any external issue tracker: SV
canonical, external canonical, or the split pattern. The patterns
and the disagreement rules are in `docs/addons/external-trackers.md`.

## Sensitivity flags

Mark any project that is *not* org-readable by default (unannounced,
NDA-bound, security-sensitive). For flagged projects the SV keeps only
the fact that work exists here; detail stays in that project's own
access-controlled space.
