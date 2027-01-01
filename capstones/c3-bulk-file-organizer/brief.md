## Scenario

A shared Downloads folder has become a hazard: filenames contain spaces, apostrophes, hashes and accents; some names differ only by case; old reports sit in nested folders; and a few files have no extension at all. Sorting this by hand invites overwrites and broken names. A script must be boring, predictable and reversible.

You are building an organizer that plans every move first, changes nothing until `--apply`, never overwrites an existing file, and can undo the last applied run from a manifest.

## What you are building

Write `organize.sh`, a Bash program that reads a target directory and moves regular files into category folders based on their extension. The default mode is a dry run that prints the exact plan. `--apply` performs the moves and writes `organize-undo.tsv`. `--undo` reverses the moves recorded in that manifest.

The default directory is `inbox`. Hidden files, directories and symlinks are skipped. Names are sanitised for portability, collisions get numeric suffixes, and every destination stays inside the target directory.

## Starter folder and workspace

From the repository root:

```bash
mkdir -p workspace/capstones/c3-bulk-file-organizer
cp -a capstones/c3-bulk-file-organizer/starter/. workspace/capstones/c3-bulk-file-organizer/
cd workspace/capstones/c3-bulk-file-organizer
chmod +x organize.sh
```

The starter contains `organize.sh` (a usage-only skeleton), `config/rules.tsv` (the extension map) and a small `inbox/` with awkward names. For the full exercise, copy the lab fixture to a separate directory:

```bash
cp -a ../../../data/names names-copy
./organize.sh --dir names-copy
./organize.sh --dir names-copy --apply
```

The manifest is written in the current directory as `organize-undo.tsv`, outside the target directory in normal use. The organizer must never move its own manifest.

## Category rules

| Category | Folder | Extensions |
|---|---|---|
| Documents | `documents/` | `txt` `md` `pdf` `doc` `docx` |
| Images | `images/` | `jpg` `jpeg` `png` `gif` |
| Data | `data/` | `csv` `json` `tsv` |
| Archives | `archives/` | `tar` `gz` `tgz` `zip` `xz` `bz2` |
| Scripts | `scripts/` | `sh` `py` `c` |
| Other | `other/` | anything else, including no extension |

Match extensions case-insensitively: `UPPER.TXT` is a document and `Photo.JPG` is an image. The category labels above are descriptive; the folder names are the lower-case values in the middle column.

## Functional requirements

1. Accept `--dir DIR` (default `inbox`), `--apply`, `--undo` and `--help`. Without `--apply` or `--undo`, run in dry-run mode and change nothing.
2. Validate that the target is an existing directory. Reject unknown options, missing option values, and combining `--apply` with `--undo`.
3. Walk only the top level of the target. Skip subdirectories, symlinks, hidden files and the manifest itself. Report how many entries were skipped.
4. Read the extension map from `config/rules.tsv` when present, falling back to the documented defaults. Match the last extension case-insensitively.
5. Sanitise destination names: lower-case ASCII letters, spaces to `-`, replace shell-hostile characters, collapse runs of `-`, trim leading and trailing `-`, keep the extension lower-cased, and preserve non-ASCII bytes rather than corrupting them.
6. Never overwrite. If the destination exists, try `name-2.ext`, `name-3.ext` and so on, inserting the suffix before the final extension. Report each collision.
7. In dry-run mode, print one line per planned move in the form `source -> destination`, followed by counts of planned, skipped and renamed entries. Create no directories and write no manifest.
8. With `--apply`, create category folders as needed, move files with quoted paths and `mv --`, and write the manifest only for moves that succeeded. Print a summary of moved, skipped and renamed entries.
9. The manifest is tab-separated with a comment line and one `source<TAB>destination` pair per move. Paths are relative to the target directory, contain no absolute paths and no `..` components.
10. `--undo` reads the manifest, recreates destination directories if needed, moves each recorded destination back to its source, and refuses any entry that is absolute or escapes the target directory. It must not delete unrelated files.
11. Handle names containing spaces, apostrophes, leading dashes and multiple dots. Skip names containing a newline or tab, because the manifest format cannot represent them safely.
12. Exit 0 on success, 1 for usage errors, and 2 for a missing directory, unreadable manifest or unsafe undo entry.

## CLI contract

```text
Usage: organize.sh [OPTIONS]

  --dir DIR    directory to organize (default: inbox)
  --apply      perform the moves and write organize-undo.tsv
  --undo       reverse the moves in organize-undo.tsv
  -h, --help   show help and exit
```

| Exit | Meaning |
|---:|---|
| 0 | Plan printed, moves applied, or undo completed |
| 1 | Usage error: unknown option, missing value, `--apply` with `--undo` |
| 2 | Runtime error: missing directory, unreadable manifest, unsafe path |

A dry run is the default. A student who runs `./organize.sh --dir names-copy` must be able to inspect the whole plan before committing.

## Input data

`data/names/` is the realistic fixture. It includes `Report Final.TXT`, `notes (draft).md`, `it's.txt`, `weird#file.txt`, `a b  c.txt`, `café.md`, `résumé.txt`, `UPPER.TXT`, `backup.tar.gz`, `README`, `.hidden` and an `old reports/2025/` directory. All content is fake lab data.

The starter `inbox/` is a smaller smoke test with `Report Final.TXT`, `notes (draft).md`, `data.csv`, `backup.tar.gz`, `run.sh`, `README` and a hidden file. Use it first, then repeat with `data/names` copied to `names-copy`.

## Safety rules

- Change files only below the selected `--dir`; never touch the original `data/` tree.
- Dry run is read-only: no directories, no manifest, no moves.
- Never overwrite; collision suffixes are mandatory.
- Skip symlinks and directories. Do not follow a symlink out of the target.
- Quote every path and use `mv --` so leading dashes are arguments, not options.
- Reject absolute paths and `..` components in the manifest during undo.
- Do not use `eval`, do not parse `ls`, and do not build commands by string concatenation.
- Keep the manifest tab-separated and newline-free.

## Milestones

1. Parse options, validate them and print `--help`.
2. Read the rules map and classify extensions.
3. Implement sanitisation and collision suffixes.
4. Print a complete dry-run plan with counts.
5. Add `--apply`, directory creation and manifest writing.
6. Add `--undo` with path-safety checks.
7. Test against the starter inbox and the full `data/names` fixture.

## Testing plan

```bash
bash -n organize.sh
shellcheck organize.sh
./organize.sh --help
./organize.sh --dir inbox
./organize.sh --dir inbox --apply
cat organize-undo.tsv
./organize.sh --dir inbox --undo
./organize.sh --dir missing
./organize.sh --dir inbox --apply --undo
```

Expected checks:

- The dry run lists `Report Final.TXT -> documents/report-final.txt`, `notes (draft).md -> documents/notes-draft.md`, `data.csv -> data/data.csv`, `backup.tar.gz -> archives/backup.tar.gz`, `run.sh -> scripts/run.sh` and `README -> other/readme`.
- `.hidden` and `old reports/` are skipped; no directory is moved.
- The dry run creates no `documents/`, `images/`, `data/`, `archives/`, `scripts/` or `other/` directory and no manifest.
- `--apply` performs exactly the planned moves, writes one manifest line per move and leaves the original inbox without regular files.
- `--undo` restores every original name and leaves the pre-existing category directories in place.
- Create `inbox/documents/report-final.txt` before applying and confirm the plan uses `report-final-2.txt`.
- `--dir missing` exits 2; `--apply --undo` exits 1; both print a clear stderr message.
- Copy `data/names` to a directory whose path contains spaces and confirm the plan and apply still work.

## Stretch goals

- Add `--manifest FILE` to choose a different undo file.
- Add `--keep-empty` or `--prune-empty` for category folders.
- Add `--dry-run` as an explicit alias for the default mode.
- Add a `--report FILE` that writes the plan as TSV for review.

## Submission checklist

- [ ] `organize.sh` is executable, uses `#!/usr/bin/env bash` and passes `bash -n`.
- [ ] ShellCheck reports no warnings.
- [ ] `--help` documents every option and exit code.
- [ ] Dry run is the default and changes nothing.
- [ ] Extension matching is case-insensitive and follows `config/rules.tsv`.
- [ ] Names are sanitised as specified, including spaces, apostrophes, hashes and accents.
- [ ] Collisions use `-2`, `-3` suffixes and never overwrite.
- [ ] Hidden files, directories, symlinks and the manifest are skipped.
- [ ] `--apply` writes a tab-separated manifest with relative paths only.
- [ ] `--undo` restores the previous names and refuses unsafe paths.
- [ ] Paths containing spaces work for `--dir` and manifest entries.
- [ ] Missing directories and bad option combinations exit non-zero.

## How the rubric is applied

| Criterion | Weight | Full marks |
|---|---:|---|
| Core organization | 25 | Every regular file lands in the correct category with the documented sanitised name |
| Rename safety and collisions | 20 | No overwrite, correct `-2`/`-3` suffixes, hostile characters handled, non-ASCII preserved |
| Dry run and undo manifest | 20 | Complete read-only plan, accurate counts, valid relative TSV, working and safe undo |
| Skips and edge cases | 15 | Hidden files, directories, symlinks, no-extension files and unsupported names are handled and reported |
| CLI and validation | 10 | Options, defaults, help, exit codes and missing-directory errors are correct |
| Robustness and style | 10 | Quoting, spaces, `mv --`, ShellCheck-clean, readable functions and no unsafe deletion |

A run that overwrites a file, moves a directory, or lets an undo escape the target directory fails the corresponding safety criterion even if the happy path looks correct.
