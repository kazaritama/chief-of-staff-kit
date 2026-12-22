#!/usr/bin/env bash
# Wait for a worker's completion marker without spending model tokens.
#
# The wait is a plain shell process: start it in the background when
# you launch a worker, and the SV is woken exactly once -- when the
# marker appears, or when the timeout expires. Do not poll for
# completion from the session instead; that burns context for nothing.
#
# Usage:
#   scripts/wait-worker-done.sh <marker-file> [timeout-seconds] [poll-seconds]
#
# Exit 0: marker found (its first line -- "completed" or "stopped" --
# is printed). Exit 1: timeout. The default timeout is 12 hours.
#
# Known limit: the wait dies with the session that started it. A
# worker stuck on a confirmation dialog places no marker, so it is
# only noticed at timeout or at the next /standup, which lists runs
# that have a .started record but no marker. See
# docs/worker-lifecycle.md.
set -u

marker="${1:?usage: wait-worker-done.sh <marker-file> [timeout-seconds] [poll-seconds]}"
timeout="${2:-43200}"
poll="${3:-30}"

elapsed=0
while [ ! -f "$marker" ]; do
  if [ "$elapsed" -ge "$timeout" ]; then
    echo "timeout after ${timeout}s waiting for: $marker" >&2
    exit 1
  fi
  sleep "$poll"
  elapsed=$((elapsed + poll))
done

echo "marker found: $marker"
head -n 1 "$marker" || true
