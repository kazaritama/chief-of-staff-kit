# Running the due check outside a session

`scripts/check-due.sh` is built to run where no Claude session
exists: it reads frontmatter, prints sections, and reports through
its exit code (0 = nothing, 1 = something overdue or due for a
check, 2 = usage error). That makes the daily due check a plain
scheduled job, not an agent task.

Why bother: deadlines do not pause on days nobody opens a session.
A check that needs an LLM to run will silently not run on exactly
the days it matters.

## Shape of the setup

1. The operating system's scheduler runs the script once a day
   against the SV repository clone. (On Windows, a scheduled task
   that invokes the script inside WSL works; on macOS or Linux,
   cron or a launchd/systemd timer.)
2. Output is appended to a dated log **outside** the repository
   (the repository is for records, not for run logs).
3. Exit 1 raises a desktop notification carrying the `--brief`
   output -- only the sections that have something in them.
   Exit 0 writes the log and stays silent.

```sh
# Example wrapper (fictional paths). The scheduler runs this.
#!/bin/sh
cd /home/you/chief-of-staff || exit 2
out="$(scripts/check-due.sh --brief)"
rc=$?
echo "$(date +%F) rc=$rc" >> /home/you/sv-logs/due-check.log
if [ "$rc" -eq 1 ]; then
  notify-send "SV due check" "$out"   # replace with your notifier
fi
exit 0
```

## Rules

- The scheduled check is read-only. It never edits tickets; filing
  the outcome is the SV's work at the next session, which will see
  the same output from `/standup`.
- `--today` exists for testing the wrapper against known dates;
  production runs never pass it.
- If the script itself starts failing (exit 2, or the wrapper
  cannot run), that is a defect to surface at the next session,
  not a silence to accept: a due check that stopped running looks
  exactly like a due check with nothing to report.
