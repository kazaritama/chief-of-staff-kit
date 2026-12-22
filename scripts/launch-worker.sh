#!/usr/bin/env bash
# Launch a worker Claude Code process for one ticket brief.
#
# Usage:
#   scripts/launch-worker.sh <repo-or-worktree-dir> <brief-file> [result-file]
#
# The worker runs headlessly in the target directory, so that
# repository's own CLAUDE.md and conventions apply. It must write its
# result to the result file and must not touch any SV management files.
#
# The default result location is the exchange directory (see
# docs/exchange-dir.md): EXCHANGE_DIR from agents.properties at the
# root of this SV repository, if set; otherwise next to the brief.
set -euo pipefail

repo_dir="${1:?usage: launch-worker.sh <repo-dir> <brief-file> [result-file]}"
brief_file="${2:?usage: launch-worker.sh <repo-dir> <brief-file> [result-file]}"

sv_root="$(cd "$(dirname "$0")/.." && pwd)"

exchange_dir=""
if [ -f "$sv_root/agents.properties" ]; then
  exchange_dir="$(grep -E '^EXCHANGE_DIR=' "$sv_root/agents.properties" | tail -n 1 | cut -d= -f2- || true)"
fi

if [ -n "${3:-}" ]; then
  result_file="$3"
elif [ -n "$exchange_dir" ]; then
  result_file="$exchange_dir/$(basename "${brief_file%.md}").result.md"
else
  result_file="${brief_file%.md}.result.md"
fi

[ -d "$repo_dir" ] || { echo "no such directory: $repo_dir" >&2; exit 1; }
[ -f "$brief_file" ] || { echo "no such brief: $brief_file" >&2; exit 1; }

# Resolve to absolute paths: the worker runs in the target directory,
# so relative paths in its instructions would point nowhere useful.
brief_file="$(cd "$(dirname "$brief_file")" && pwd)/$(basename "$brief_file")"
mkdir -p "$(dirname "$result_file")"
result_file="$(cd "$(dirname "$result_file")" && pwd)/$(basename "$result_file")"

prompt="$(cat "$brief_file")

---
Instructions from the supervisor:
- Work only within the scope in the brief above.
- When done, write a result file at: $result_file
  containing: summary of changes, tests run and their results,
  open questions, and anything you changed that the brief did not
  anticipate.
- Do not push, do not open pull requests, do not modify files outside
  this repository."

cd "$repo_dir"
claude -p "$prompt"
echo "worker finished; expect result at: $result_file"
