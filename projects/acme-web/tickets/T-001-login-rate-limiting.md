---
id: T-001
title: Add rate limiting to the login endpoint
status: in-review
project: acme-web
parent:
depends_on:
repo: ~/src/acme-web
branch: t-001-login-rate-limit
worktree: ~/src/acme-web-t001
result_path: ~/sv-exchange/t-001/brief.result.md
run_id: 1a2b3c4d
decisions: 2026-01-05-worker-processes
refs:
due: 2026-01-09
waiting_on:
next_check:
next_action: File the review outcome, then brief T-002
created: 2026-01-05
---

# T-001: Add rate limiting to the login endpoint (example)

## Why

Repeated credential-stuffing attempts against /login in December.
Decision context:
[2026-01-05-worker-processes](projects/acme-web/decisions/2026-01-05-worker-processes.md)
is unrelated; this follows the security review of 2026-01-03
(org-internal doc).

## Acceptance criteria

- [ ] POST /login is limited per account and per IP
- [ ] Limits and window are configuration, not constants
- [ ] Exceeding the limit returns 429 with Retry-After
- [ ] Existing login tests pass; new tests cover limit and reset

## Scope

- In: /login only, config, tests
- Out: other endpoints, CAPTCHA, account lockout policy

## Brief for the worker

Read the repo CLAUDE.md first. Use the existing middleware pattern in
src/middleware/. Do not add new dependencies. Run `npm test` and
report the full result in your result file.

## Result (filled by the SV from the worker's result file)

- Summary: middleware added, limits in config, 429 + Retry-After done
- Tests: npm test -- 142 passed, 3 new
- Open questions: none
- Follow-ups filed: [T-002](projects/acme-web/tickets/T-002-signup-rate-limiting.md) (apply the same pattern to /signup) proposed
