#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: job-queue.sh QUEUE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'job-queue.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
names=(); codes=(); pids=()
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  case "$line" in ''|'#'*) continue ;; esac
  read -r name code extra <<< "$line"
  if [ -z "${name:-}" ] || [ -z "${code:-}" ] || [ -n "${extra:-}" ] || ! [[ $code =~ ^[0-9]+$ ]] || [ "$((10#$code))" -gt 255 ]; then
    printf 'job-queue.sh: bad line %d: %s\n' "$n" "$line" >&2; exit 1
  fi
  names+=("$name"); codes+=("$((10#$code))")
done < "$1"
for i in "${!names[@]}"; do
  bash -c "exit ${codes[$i]}" &
  pids+=("$!")
done
failed=0
for i in "${!names[@]}"; do
  if wait "${pids[$i]}"; then st=0; else st=$?; fi
  if [ "$st" -ne 0 ]; then failed=$((failed + 1)); fi
  printf '%s=%s checked=yes\n' "${names[$i]}" "${codes[$i]}"
done
printf 'total=%d failed=%d\n' "${#names[@]}" "$failed"
