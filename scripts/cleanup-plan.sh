#!/usr/bin/env bash
# Plan worktree and branch cleanup. READ-ONLY: this script deletes
# nothing. It sorts worktrees and topic branches into "safe to
# remove" and "needs review", and prints the commands for a human
# to run. Deletion itself is scripts/reset-worktree.sh.
#
# Run inside the repository to clean (the SV repository, or a target
# repository whose worker worktrees accumulated).
#
# A worktree is "safe" when its branch is fully merged into main
# and it holds no uncommitted files. The integration branch (default
# agent/sv, override with INTEGRATION_BRANCH) is never a candidate.
# Session tools may create branches named worktree-<name> alongside
# the agent/<topic> convention; both are examined.
set -u

integration="${INTEGRATION_BRANCH:-agent/sv}"
main_branch="${MAIN_BRANCH:-main}"

echo "== Worktrees =="
git worktree list --porcelain | awk '/^worktree /{print $2}' | while read -r wt; do
  [ "$wt" = "$(git rev-parse --show-toplevel)" ] && continue
  branch="$(git -C "$wt" branch --show-current 2>/dev/null || echo '?')"
  [ "$branch" = "$integration" ] && { echo "KEEP   $wt  ($branch: integration branch, checked out here -- release it)"; continue; }
  dirty="$(git -C "$wt" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  if git merge-base --is-ancestor "$branch" "$main_branch" 2>/dev/null; then merged=yes; else merged=no; fi
  locked=""; git worktree list --porcelain | grep -A2 "^worktree $wt\$" | grep -q '^locked' && locked=yes
  if [ "$merged" = yes ] && [ "$dirty" = "0" ] && [ -z "$locked" ]; then
    echo "SAFE   $wt  ($branch)"
    echo "         git worktree remove \"$wt\" && git branch -d $branch"
  else
    echo "REVIEW $wt  ($branch: merged=$merged uncommitted=$dirty locked=${locked:-no})"
    if [ "$dirty" != "0" ]; then
      git -C "$wt" status --porcelain | while read -r line; do
        p="${line#???}"
        if git cat-file -e "$main_branch:$p" 2>/dev/null && git show "$main_branch:$p" | cmp -s - "$wt/$p"; then
          echo "         uncommitted but identical to $main_branch: $p"
        else
          echo "         uncommitted: $p"
        fi
      done
    fi
  fi
done

echo
echo "== Topic branches not checked out anywhere =="
checked_out="$(git worktree list --porcelain | awk '/^branch /{sub("refs/heads/","",$2); print $2}')"
git for-each-ref --format='%(refname:short)' refs/heads/ | while read -r b; do
  case "$b" in "$integration"|"$main_branch") continue ;; esac
  case "$b" in agent/*|worktree-*) ;; *) continue ;; esac
  printf '%s\n' "$checked_out" | grep -qx "$b" && continue
  if git merge-base --is-ancestor "$b" "$main_branch" 2>/dev/null; then
    echo "SAFE   $b"
    echo "         git branch -d $b"
  else
    echo "REVIEW $b  (not merged into $main_branch)"
  fi
done
