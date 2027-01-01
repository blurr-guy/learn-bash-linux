#!/usr/bin/env bash
set -euo pipefail
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "usage: backup-tree.sh SRC BACKUP_ROOT LABEL" >&2; exit 2; fi
src=$1
root=$2
label=$3
if [ ! -d "$src" ]; then printf 'backup-tree.sh: not a directory: %s\n' "$src" >&2; exit 1; fi
if ! [[ $label =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]]; then echo "usage: backup-tree.sh SRC BACKUP_ROOT LABEL" >&2; exit 2; fi
mkdir -p -- "$root"
if [ -e "$root/$label" ]; then printf 'backup-tree.sh: already exists: %s/%s\n' "$root" "$label" >&2; exit 1; fi
stage=$(mktemp -d "$root/.backup.XXXXXX")
cleanup() {
  if [ -n "${stage:-}" ] && [ -d "$stage" ]; then rm -rf -- "$stage"; fi
}
trap cleanup EXIT
cp -Rp -- "$src"/. "$stage"/
if ! diff -r -- "$src" "$stage" >/dev/null 2>&1; then echo "backup-tree.sh: verification failed" >&2; exit 1; fi
files=0
while IFS= read -r -d '' _f; do files=$((files + 1)); done < <(find "$src" -type f -print0)
mv -- "$stage" "$root/$label"
stage=''
printf 'backed-up=%s files=%d\n' "$label" "$files"
