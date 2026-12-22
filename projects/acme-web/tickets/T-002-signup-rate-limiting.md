---
id: T-002
title: Apply the login rate-limit pattern to /signup
status: on-hold
project: acme-web
parent: T-001
depends_on: T-001
repo: ~/src/acme-web
branch:
worktree:
result_path:
run_id:
decisions:
refs:
due:
waiting_on:
next_check:
next_action: Resume when T-001 is live and its limits have been measured for a week
created: 2026-01-05
---

# T-002: Apply the login rate-limit pattern to /signup (example)

## Why

Follow-up filed from the [T-001](projects/acme-web/tickets/T-001-login-rate-limiting.md) result. Put on hold the same day:
whether /signup needs the same limits depends on what the login
limiter shows in production, so this waits for a trigger, not a
date. (Work log: 2026-01-05, proposed by the SV from the [T-001](projects/acme-web/tickets/T-001-login-rate-limiting.md)
result; put on hold by the user, same day.)

## Acceptance criteria

- [ ] To be written when the ticket resumes, from [T-001](projects/acme-web/tickets/T-001-login-rate-limiting.md)'s measured
      limits

## Scope

- In: /signup only
- Out: everything else
