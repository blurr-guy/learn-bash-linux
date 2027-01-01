## Scenario

A lab machine needs a nightly backup of `data/backup-src/`. Earlier attempts published partial archives, deleted unrelated files and logged nothing. Build a job that is atomic, observable and cron-safe.

## What you are building

`backup.sh` archives a source into `backups/`, rotates only its own archives, logs each run and proves a restore works. Defaults: source `data/backup-src`, destination `backups`, retention 14; supports any cwd and paths with spaces.

## Starter and workspace

From the repository root:

```bash
mkdir -p workspace/capstones/c1-backup-rotation-logging
cp -a capstones/c1-backup-rotation-logging/starter/. workspace/capstones/c1-backup-rotation-logging/
cd workspace/capstones/c1-backup-rotation-logging && chmod +x backup.sh
cp -a ../../../data/backup-src fixture-src
```

Starter: `backup.sh` (skeleton), `config/backup.conf`, `sample-src/` (smoke test). Defaults resolve from cwd: run from repo root, or pass paths here. Never edit `data/`.

## Functional requirements

1. Accept `--source DIR`, `--dest DIR`, `--keep N`, repeatable `--exclude PATTERN`, `--dry-run` and `--help`.
2. Validate that source is a directory, destination is creatable and writable, and `N` is a positive integer; reject unknown options and missing values.
3. Create gzip `backup-YYYYMMDD-HHMMSS.tar.gz` (one timestamp) via `.part`, rename only if `tar` succeeds, and never publish a partial archive. Exclude `cache`, `*.tmp` and each `--exclude`.
4. Use an `EXIT` trap to remove the current `.part` on failure and report to stderr; leave renamed archives alone.
5. Append timestamped lines to `$dest/backup.log`: start, paths, included count, archive name/size, rotation and errors.
6. Keep the newest `N` files exactly matching `backup-[0-9]{8}-[0-9]{6}.tar.gz`; delete only older matches, never other files, directories or symlinks.
7. Print a summary (archive, size, included, rotated, log path). `--dry-run` prints the plan and changes nothing.
8. In `README.md`, document a restore test: list, extract into a fresh directory and diff with the source using the same exclusions.

## CLI and exit codes

Options: `--source DIR` (default `data/backup-src`), `--dest DIR` (`backups`), `--keep N` (`14`), repeatable `--exclude PATTERN` (defaults `cache`, `*.tmp`), `--dry-run`, `-h`/`--help`.

Exit `0` on success or help; `1` for usage errors (bad option, missing value, invalid `N`); `2` for runtime failures (missing source, unwritable destination, `tar` failure). Errors go to stderr; never print a success summary unless the archive was published.

## Input and safety

`data/backup-src/` has `docs/`, `config/`, `db/` (included) and `cache/*.tmp` (excluded). Use only this fake fixture.

- Read the source; write only below the destination and workspace.
- Never delete source files, use unquoted `rm` globs, or run `rm -rf "$dest"`.
- Quote expansions, support spaces, avoid `eval` and `ls` parsing, and never follow symlinks outside the source.
- A dry run is read-only.

## Milestones

1. Parse options and `--help`.
2. Validate inputs with clear stderr messages.
3. Build the archive into `.part` with exclusions.
4. Add the trap, atomic rename and logging.
5. Add rotation, dry-run plan and summary.
6. Test and write restore instructions.

## Testing plan

```bash
bash -n backup.sh && shellcheck backup.sh
./backup.sh --help
./backup.sh --source sample-src --dest backups-smoke --keep 3
tar -tzf backups-smoke/backup-*.tar.gz
./backup.sh --source sample-src --dest backups-smoke --keep 3
./backup.sh --keep 0
./backup.sh --source missing-dir
```

Expected: the archive has `docs/`, `config/` and `db/` but no `cache/` or `*.tmp`; `--keep 1` removes only the older matching archive and spares unrelated files; `--keep 0` and bad options exit 1; a missing source exits 2 with no `.part`; `--dry-run` writes nothing. Repeat with `sample-src` in a path with spaces.

```bash
archive="$(printf '%s\n' backups-smoke/backup-*.tar.gz | tail -n 1)"
mkdir -p restore-test && tar -xzf "$archive" -C restore-test
diff -r --exclude=cache --exclude='*.tmp' sample-src restore-test
```

## Stretch goals

Add `--verify` (`tar -tzf`), a lock file against overlapping cron runs, `--exclude-from FILE`, or a checksum beside each archive.

## Submission checklist

- [ ] `backup.sh` is executable, uses `#!/usr/bin/env bash`, and passes `bash -n` and ShellCheck.
- [ ] `--help` documents options and exit codes; defaults, explicit paths and spaces work.
- [ ] Archive uses `.part`; no `.part` remains after success or failure; failures exit 2 with stderr and publish nothing.
- [ ] Default and custom exclusions work, and `--dry-run` changes nothing.
- [ ] Rotation keeps the newest N, deletes only matches and spares unrelated files.
- [ ] `backup.log` has timestamped start, count, archive, rotation and error lines.
- [ ] `README.md` contains a restore test you actually ran.

## How the rubric is applied

The rubric totals 100: core behaviour 30, safety and atomicity 20, rotation and logging 20, CLI and validation 15, robustness and style 10, restore documentation 5. Full marks require a normal run, failure cleanup, rotation and restore evidence; partial credit rewards a correct core with gaps. Deleting arbitrary files, publishing a partial archive, or writing outside the destination fails safety.
