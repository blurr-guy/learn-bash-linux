# Project Ideas

Pick one, or use it as a starting point and make the problem your own. Every idea here is
small enough to finish in 3–5 hours, runs offline with fake data, and can be graded with the
rubric you write. Do not pick something you already built as a module exercise.

| # | Idea | Input | Output | Skills it shows |
|---:|---|---|---|---|
| 1 | `class-report` — marks report generator | a `Roll,Name,Branch,Marks` CSV | totals, averages, grade bands, top 3, saved to a file or stdout | arrays, validation, `printf`, reporting |
| 2 | `photo-sorter` — sort a folder by date/extension | a directory of files | `YYYY/MM/` folders or category folders, dry-run, undo manifest | loops, globbing, paths, atomic moves |
| 3 | `logdigest` — access-log digest | a web-server access log | request counts, top IPs, status classes, error paths, hourly histogram | awk/sed/sort, pipelines, numeric checks |
| 4 | `vault-sync` — checksummed backup set | a source directory | dated `tar.gz` archives, manifest with `sha256sum`, pruning of old sets | tar, hashes, traps, rotation |
| 5 | `attendance` — attendance tracker | a `Roll,Name,Branch,Marks`-like CSV of absences or a pipe-delimited file | percentage per student, defaulters list, monthly summary | CSV parsing, associative arrays, functions |
| 6 | `pocket-cron` — plain-English schedule explainer | a crontab-style file | validates 5-field lines, explains each schedule, flags common mistakes | pattern matching, date logic, validation |
| 7 | `disk-watch` — disk quota auditor | `df -P` output saved as a fixture file | mount-by-mount usage, warns above thresholds, exit code by worst state | parsing, thresholds, exit codes |
| 8 | `hosts-doctor` — `/etc/hosts` checker | a hosts-format file plus a list of names | duplicates, invalid entries, mapping check, suggested fixes | regex, case-insensitive matching, normalisation |
| 9 | `tree-report` — project inventory | a directory tree | counts by extension, largest files, empty directories, Markdown report | find/du logic or pure loops, formatting |
| 10 | `flashcards` — quiz-from-a-file | pipe-delimited question/answer file | shuffled or ordered drill mode, scoring, missed-items review, progress file | interactive `read`, arrays, functions, state |
| 11 | `tidy-text` — text-file normaliser | one or more text files | CRLF→LF, trailing whitespace, blank-line policy, summary, dry-run | sed/awk, file safety, options |
| 12 | `deps-report` — shell-script dependency scanner | a directory of `.sh` files | which external commands each script calls, missing-command warnings | regex, loops, sorting, reporting |

## Shaping your idea

- **One sentence, one user.** If you cannot say who uses it and why in two sentences, narrow it.
- **One input, one output.** A clear input format and a clear result (stdout, a report file
  or a finished directory tree). Avoid tools with three unrelated modes.
- **Testable offline.** Use a small fake fixture in your own folder. No internet, no root.
- **A destructive step needs a guard.** Anything that moves, overwrites or deletes must have
  `--dry-run` (or a confirmation) and an undo/backup story.
- **Define done before you code.** Fill in the failure table in `PROJECT_SPEC_TEMPLATE.md`
  first; it becomes your test list.

## Ideas to avoid for this capstone

- A "to-do manager" or "backup script" identical to capstones C1 or C6 (choose a different
  problem unless you are adding a genuinely new dimension).
- Anything needing a running server, real DNS, a database or root privileges.
- A full programming language, text editor or game — too large to finish and test well.
