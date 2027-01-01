#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: verify-manifest.sh MANIFEST DIR" >&2; exit 2; fi
manifest=$1
dir=$2
if [ ! -f "$manifest" ] || [ ! -r "$manifest" ]; then printf 'verify-manifest.sh: cannot read manifest: %s\n' "$manifest" >&2; exit 1; fi
if [ ! -d "$dir" ]; then printf 'verify-manifest.sh: not a directory: %s\n' "$dir" >&2; exit 1; fi
declare -A seen=()
paths=()
digests=()
n=0
while IFS= read -r raw || [ -n "$raw" ]; do
  line=${raw%$'\r'}
  n=$((n + 1))
  if [[ $line =~ ^[[:space:]]*$ ]] || [[ $line == \#* ]]; then continue; fi
  bad=0
  if [[ ! $line =~ ^([0-9A-Fa-f]{64})\ \ (.+)$ ]]; then
    bad=1
  fi
  if [ "$bad" -eq 0 ]; then
    digest=${BASH_REMATCH[1]}
    path=${BASH_REMATCH[2]}
    if [[ ! $path =~ ^[A-Za-z0-9._/-]+$ ]] || [[ $path == /* ]] || [[ $path == */ ]] || [[ $path == *//* ]]; then bad=1; fi
  fi
  if [ "$bad" -eq 0 ]; then
    IFS=/ read -r -a segs <<< "$path"
    for seg in "${segs[@]}"; do
      if [ -z "$seg" ] || [ "$seg" = "." ] || [ "$seg" = ".." ]; then bad=1; break; fi
    done
  fi
  if [ "$bad" -eq 0 ] && [ -n "${seen[$path]:-}" ]; then bad=1; fi
  if [ "$bad" -ne 0 ]; then
    printf 'verify-manifest.sh: bad manifest line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  seen["$path"]=1
  paths+=("$path")
  digests+=("$digest")
done < "$manifest"
ok=0
mismatch=0
missing=0
for ((i = 0; i < ${#paths[@]}; i++)); do
  path=${paths[i]}
  expected=${digests[i],,}
  full="$dir/$path"
  if [ ! -f "$full" ] || [ ! -r "$full" ]; then
    printf 'missing %s\n' "$path"
    missing=$((missing + 1))
    continue
  fi
  actual=$(sha256sum -- "$full" | cut -d' ' -f1)
  if [ "$actual" = "$expected" ]; then
    printf 'ok %s\n' "$path"
    ok=$((ok + 1))
  else
    printf 'mismatch %s\n' "$path"
    mismatch=$((mismatch + 1))
  fi
done
printf 'ok=%d mismatch=%d missing=%d\n' "$ok" "$mismatch" "$missing"
[ "$mismatch" -eq 0 ] && [ "$missing" -eq 0 ]
