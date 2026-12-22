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

# Run ID and completion markers (see docs/worker-lifecycle.md).
run_id="$(od -An -tx1 -N4 /dev/urandom | tr -d ' \n')"
marker_dir="$(dirname "$result_file")"
marker_file="$marker_dir/$run_id.done"
printf '%s\n%s\n' "$(date -Iseconds)" "$repo_dir" > "$marker_dir/$run_id.started" || true

prompt="$(cat "$brief_file")

---
Instructions from the supervisor:
- Work only within the scope in the brief above.
- When done, write a result file at: $result_file
  containing: summary of changes, tests run and their results,
  open questions, and anything you changed that the brief did not
  anticipate.
- Do not push, do not open pull requests, do not modify files outside
  this repository.
- Completion marker (run ID: $run_id): only after the result file is
  completely written, create the marker file $marker_file -- write
  $marker_file.tmp first, then rename it into place. Its first line
  is \"completed\" if you finished, \"stopped\" if you stopped partway.
- If you are asked to resume work in this session after placing the
  marker, first rename the marker to $marker_dir/$run_id.resumed,
  then work, rewrite the result file, and place the marker again."

if [ -f "$sv_root/docs/worker-contract.md" ]; then
  prompt="$prompt

---
Worker contract (standing terms, attached by the launcher -- the
brief does not need to repeat them):
$(cat "$sv_root/docs/worker-contract.md")"
fi

cd "$repo_dir"
rc=0
claude -p "$prompt" || rc=$?
printf '%s\n%s\n' "$(date -Iseconds)" "$rc" > "$marker_dir/$run_id.ended" || true
echo "worker finished (exit $rc); expect result at: $result_file"
exit "$rc"
