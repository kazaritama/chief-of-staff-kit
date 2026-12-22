#!/usr/bin/env bash
# List tickets that are overdue or due for a check, from frontmatter.
#
# Read-only. Dates live in ticket frontmatter (due:, next_check:) and
# nowhere else; this script is the reader that makes that rule pay
# off. On-hold tickets are excluded from both lists and reported as
# a count only -- a hold is a decision, not a missed deadline.
#
# Usage: scripts/check-due.sh
set -u
cd "$(dirname "$0")/.."

today="$(date +%F)"
overdue=""
checkdue=""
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

if [ -n "$overdue" ]; then
  echo "Overdue:$overdue"
fi
if [ -n "$checkdue" ]; then
  echo "Check due:$checkdue"
fi
echo "On hold (excluded): $onhold"
if [ -z "$overdue" ] && [ -z "$checkdue" ]; then
  echo "Nothing overdue, nothing due for a check."
fi
