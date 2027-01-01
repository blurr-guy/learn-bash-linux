#!/usr/bin/env bash
# Exercise 05 — Repair insecure permissions (reference solution)
set -euo pipefail

umask 022
rm -rf sweep
mkdir -p sweep/dropbox

printf 'public\n' > sweep/public.txt
chmod 666 sweep/public.txt

printf 'team\n' > sweep/team.txt
chmod 664 sweep/team.txt

printf 'private\n' > sweep/private.txt
chmod 600 sweep/private.txt

printf '#!/bin/sh\necho tool\n' > sweep/tool
chmod 4755 sweep/tool

printf '#!/bin/sh\necho old tool\n' > sweep/old-tool
chmod 2755 sweep/old-tool

chmod 1777 sweep/dropbox

while IFS= read -r path; do
  chmod o-w "$path"
  printf 'fixed world-writable: %s\n' "$path"
done < <(find sweep -type f -perm -o+w | sort)

while IFS= read -r path; do
  chmod ug-s "$path"
  printf 'fixed special bits: %s\n' "$path"
done < <(find sweep -type f -perm /6000 | sort)
