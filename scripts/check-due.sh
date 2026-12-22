#!/usr/bin/env bash
# List tickets that are overdue or due for a check, from frontmatter.
#
# Read-only. Dates live in ticket frontmatter (due:, next_check:) and
# nowhere else; this script is the reader that makes that rule pay
# off. On-hold tickets are excluded from both lists and reported as
# a count only -- a hold is a decision, not a missed deadline.
# Decision records whose `due` has passed while still active are
# listed too.
#
# Usage:
#   scripts/check-due.sh [--today YYYY-MM-DD] [--brief]
#
# --today overrides the reference date (for testing).
# --brief prints only the sections that have content, and nothing
# when there is nothing to report; use it from a SessionStart hook
# or a notification.
#
# Exit codes: 0 = nothing to report, 1 = something is overdue or due
# for a check, 2 = usage error. The exit code is the contract that
# lets this run outside a session (see docs/due-check-scheduler.md):
# a scheduler can notify on exit 1 without any LLM involved.
set -u
cd "$(dirname "$0")/.."

today="$(date +%F)"
brief=0
while [ $# -gt 0 ]; do
  case "$1" in
    --today) today="${2:?--today needs a date}"; shift 2 ;;
    --brief) brief=1; shift ;;
    *) echo "usage: check-due.sh [--today YYYY-MM-DD] [--brief]" >&2; exit 2 ;;
  esac
done

overdue=""
checkdue=""
decisions_due=""
onhold=0

field() { # file key -> value (frontmatter only, comment stripped)
  awk -v key="$2" '
    NR == 1 && $0 == "---" { infm = 1; next }
    infm && $0 == "---" { exit }
    infm && index($0, key ":") == 1 {
      v = substr($0, length(key) + 2)
      sub(/#.*/, "", v)
      gsub(/^[ \t]+|[ \t]+$/, "", v)
      print v
      exit
    }' "$1"
}

for f in projects/*/tickets/*.md; do
  case "$f" in *TEMPLATE*) continue ;; esac
  status="$(field "$f" status)"
  case "$status" in
    done|dropped|withdrawn) continue ;;
  esac
  if [ "$status" = "on-hold" ]; then
    onhold=$((onhold + 1))
    continue
  fi
  id="$(field "$f" id)"
  due="$(field "$f" due)"
  next_check="$(field "$f" next_check)"
  if [ -n "$due" ] && [ "$due" \< "$today" ]; then
    overdue="$overdue
  $id  due $due  ($f)"
  fi
  if [ -n "$next_check" ] && [ "$next_check" != "none" ] && [ ! "$next_check" \> "$today" ]; then
    checkdue="$checkdue
  $id  next_check $next_check  ($f)"
  fi
done

for f in projects/*/decisions/*.md; do
  case "$f" in *TEMPLATE*) continue ;; esac
  [ "$(field "$f" status)" = "active" ] || continue
  due="$(field "$f" due)"
  if [ -n "$due" ] && [ "$due" \< "$today" ]; then
    decisions_due="$decisions_due
  $(field "$f" id)  due $due  ($f)"
  fi
done

found=0
if [ -n "$overdue" ]; then echo "Overdue:$overdue"; found=1; fi
if [ -n "$checkdue" ]; then echo "Check due:$checkdue"; found=1; fi
if [ -n "$decisions_due" ]; then echo "Decision records past due:$decisions_due"; found=1; fi

if [ "$brief" -eq 0 ]; then
  echo "On hold (excluded): $onhold"
  if [ "$found" -eq 0 ]; then
    echo "Nothing overdue, nothing due for a check."
  fi
fi

[ "$found" -eq 1 ] && exit 1
exit 0
