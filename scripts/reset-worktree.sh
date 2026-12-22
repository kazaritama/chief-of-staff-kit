#!/usr/bin/env bash
# Reset (remove) a worktree and its topic branch, whatever state it
# is in -- with backups taken first. The destructive counterpart to
# scripts/cleanup-plan.sh: that one judges, this one deletes.
#
# Usage:
#   scripts/reset-worktree.sh [--yes] <worktree-path>
#   scripts/reset-worktree.sh [--yes] --all
#
# Without --yes this only prints what would happen.
#
# Before anything is removed:
#   - commits not reachable from the integration branch are kept as
#     a ref: refs/backup/<branch>-<timestamp>
#   - uncommitted files (tracked changes and untracked files) are
#     copied to $SV_BACKUP_DIR/<branch>-<timestamp>/, outside git
#     (default SV_BACKUP_DIR: ~/sv-worktree-backups)
#   - placeholder files a sandbox substitutes (symlinks to
#     /dev/null) are not evacuated; they are artifacts, not work
#
# --all processes every non-main worktree and skips locked ones.
# Naming a locked worktree explicitly unlocks it first.
#
# Note: inside some sandboxes `git worktree remove` and `prune`
# fail midway; then cleanup stays a manual job for a human in a
# normal terminal, and this script's backup step is the part worth
# running first.
set -u

integration="${INTEGRATION_BRANCH:-agent/sv}"
backup_root="${SV_BACKUP_DIR:-$HOME/sv-worktree-backups}"
yes=0
targets=""

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) yes=1; shift ;;
    --all) targets="__ALL__"; shift ;;
    *) targets="$targets $1"; shift ;;
  esac
done
[ -n "$targets" ] || { echo "usage: reset-worktree.sh [--yes] (--all | <worktree-path>...)" >&2; exit 2; }

main_wt="$(git rev-parse --show-toplevel)"

reset_one() {
  wt="$1"
  [ "$wt" = "$main_wt" ] && { echo "skip $wt (main checkout)"; return; }
  branch="$(git -C "$wt" branch --show-current 2>/dev/null || echo '')"
  stamp="$(date +%Y%m%d%H%M%S)"
  name="${branch:-detached}"
  echo "== $wt (branch: $name) =="
  if git worktree list --porcelain | grep -A2 "^worktree $wt\$" | grep -q '^locked'; then
    echo "  locked worktree"
    [ "$yes" -eq 1 ] && git worktree unlock "$wt" || echo "  (would unlock: named explicitly)"
  fi
  # Back up commits not on the integration branch.
  if [ -n "$branch" ] && ! git merge-base --is-ancestor "$branch" "$integration" 2>/dev/null; then
    ref="refs/backup/$name-$stamp"
    echo "  backup ref: $ref"
    [ "$yes" -eq 1 ] && git update-ref "$ref" "$branch"
  fi
  # Evacuate uncommitted files.
  dest="$backup_root/$name-$stamp"
  git -C "$wt" status --porcelain -uall | while read -r line; do
    p="${line#???}"
    src="$wt/$p"
    if [ -L "$src" ] && [ "$(readlink "$src")" = "/dev/null" ]; then
      echo "  skip placeholder: $p"
      continue
    fi
    [ -f "$src" ] || continue
    echo "  evacuate: $p -> $dest/$p"
    if [ "$yes" -eq 1 ]; then
      mkdir -p "$dest/$(dirname "$p")"
      cp "$src" "$dest/$p"
    fi
  done
  echo "  remove worktree${branch:+ and branch $branch}"
  if [ "$yes" -eq 1 ]; then
    git worktree remove --force "$wt" || { echo "  worktree remove failed; remove manually" >&2; return 1; }
    [ -n "$branch" ] && git branch -D "$branch" || true
  fi
}

if [ "$targets" = "__ALL__" ]; then
  git worktree list --porcelain | awk '/^worktree /{print $2}' | while read -r wt; do
    [ "$wt" = "$main_wt" ] && continue
    if git worktree list --porcelain | grep -A2 "^worktree $wt\$" | grep -q '^locked'; then
      echo "skip $wt (locked; name it explicitly to unlock)"
      continue
    fi
    reset_one "$wt"
  done
else
  for wt in $targets; do reset_one "$wt"; done
fi

[ "$yes" -eq 0 ] && echo "(dry run: nothing changed; re-run with --yes)"
exit 0
