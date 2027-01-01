#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "usage: release-gate.sh PACKAGE MANIFEST AUTH_LOG" >&2; exit 2; fi
package=$1
manifest=$2
log=$3
if [ ! -d "$package" ]; then printf 'release-gate.sh: not a directory: %s\n' "$package" >&2; exit 1; fi
if [ ! -f "$manifest" ] || [ ! -r "$manifest" ]; then printf 'release-gate.sh: cannot read manifest: %s\n' "$manifest" >&2; exit 1; fi
if [ ! -f "$log" ] || [ ! -r "$log" ]; then printf 'release-gate.sh: cannot read log: %s\n' "$log" >&2; exit 1; fi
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
    printf 'release-gate.sh: bad manifest line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  seen["$path"]=1
  paths+=("$path")
  digests+=("$digest")
done < "$manifest"
integrity_findings=0
while IFS= read -r path; do
  expected=''
  for ((i = 0; i < ${#paths[@]}; i++)); do
    if [ "${paths[i]}" = "$path" ]; then expected=${digests[i],,}; break; fi
  done
  full="$package/$path"
  if [ ! -f "$full" ] || [ ! -r "$full" ]; then
    printf 'integrity missing %s\n' "$path"
    integrity_findings=$((integrity_findings + 1))
  else
    actual=$(sha256sum -- "$full" | cut -d' ' -f1)
    if [ "$actual" = "$expected" ]; then
      printf 'integrity ok %s\n' "$path"
    else
      printf 'integrity mismatch %s\n' "$path"
      integrity_findings=$((integrity_findings + 1))
    fi
  fi
done < <(if [ "${#paths[@]}" -gt 0 ]; then printf '%s\n' "${paths[@]}" | LC_ALL=C sort; fi)
printf 'integrity_findings=%d\n' "$integrity_findings"
permission_findings=0
while IFS= read -r -d '' f; do
  mode=$(stat -c '%a' -- "$f")
  if (( (0$mode & 0002) != 0 )); then
    printf 'world-writable %s %s\n' "$mode" "$f"
    permission_findings=$((permission_findings + 1))
  fi
  if (( (0$mode & 04000) != 0 )); then
    printf 'setuid %s %s\n' "$mode" "$f"
    permission_findings=$((permission_findings + 1))
  fi
  if (( (0$mode & 02000) != 0 )); then
    printf 'setgid %s %s\n' "$mode" "$f"
    permission_findings=$((permission_findings + 1))
  fi
done < <(find "$package" -type f -print0 | LC_ALL=C sort -z)
printf 'permission_findings=%d\n' "$permission_findings"
awk '
{
  sub(/\r$/, "")
  if ($0 ~ /Failed password for/) {
    for (i = 1; i <= NF; i++) {
      if ($i == "from") { fail[$(i + 1)]++; total++; break }
    }
  }
}
END {
  m = 0
  for (ip in fail) if (fail[ip] >= 3) keys[++m] = ip
  for (i = 2; i <= m; i++) {
    k = keys[i]; j = i - 1
    while (j > 0 && (fail[keys[j]] < fail[k] || (fail[keys[j]] == fail[k] && keys[j] > k))) {
      keys[j + 1] = keys[j]; j--
    }
    keys[j + 1] = k
  }
  for (i = 1; i <= m; i++) printf "suspicious %s failed=%d\n", keys[i], fail[keys[i]]
  printf "suspicious_ips=%d\n", m
  printf "failed_events=%d\n", total + 0
}' "$log"
if [ "$integrity_findings" -eq 0 ] && [ "$permission_findings" -eq 0 ]; then
  suspicious=$(awk '{ sub(/\r$/, ""); if ($0 ~ /Failed password for/) { for (i = 1; i <= NF; i++) if ($i == "from") { f[$(i + 1)]++; break } } } END { m = 0; for (ip in f) if (f[ip] >= 3) m++; print m }' "$log")
  if [ "$suspicious" -eq 0 ]; then
    printf 'verdict=pass\n'
    exit 0
  fi
fi
printf 'verdict=fail\n'
exit 1
