#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: endpoint-list.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'endpoint-list.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
endpoints=()
n=0
while IFS= read -r raw || [ -n "$raw" ]; do
  line=${raw%$'\r'}
  n=$((n + 1))
  if [ -z "$line" ] || [[ $line == \#* ]]; then continue; fi
  extra=''
  if ! read -r name host port extra <<< "$line"; then :; fi
  bad=0
  if [ -z "$name" ] || [ -n "$extra" ] || [[ ! $name =~ ^[A-Za-z][A-Za-z0-9_-]*$ ]]; then bad=1; fi
  if [ "$bad" -eq 0 ]; then
    if [[ ! $host =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then bad=1; fi
  fi
  if [ "$bad" -eq 0 ]; then
    IFS=. read -r -a oct <<< "$host"
    for o in "${oct[@]}"; do
      if [[ ! $o =~ ^(0|[1-9][0-9]{0,2})$ ]] || (( 10#$o > 255 )); then bad=1; break; fi
    done
  fi
  if [ "$bad" -eq 0 ]; then
    if [[ ! $port =~ ^[0-9]+$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then bad=1; fi
  fi
  if [ "$bad" -ne 0 ]; then
    printf 'endpoint-list.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  endpoints+=("http://$host/$((10#$port))/$name")
done < "$file"
printf 'count=%d\n' "${#endpoints[@]}"
for url in "${endpoints[@]}"; do printf 'endpoint=%s\n' "$url"; done
