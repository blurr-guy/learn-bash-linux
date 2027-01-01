#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: exposed-services.sh SSFILE SERVICES" >&2
  exit 2
fi
ss_file="$1"
services_file="$2"
for f in "$ss_file" "$services_file"; do
  if [ ! -f "$f" ]; then
    printf 'exposed-services.sh: not a file: %s\n' "$f" >&2
    exit 1
  fi
done
declare -A svc=()
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%%#*}"
  read -r -a parts <<< "$line" || true
  if [ "${#parts[@]}" -ge 2 ] && [ -z "${svc[${parts[1]}]+x}" ]; then
    svc["${parts[1]}"]="${parts[0]}"
  fi
done < "$services_file"
declare -A seen=()
ports=()
first=1
while IFS= read -r line || [ -n "$line" ]; do
  if [ "$first" -eq 1 ]; then
    first=0
    continue
  fi
  read -r -a f <<< "$line" || true
  [ "${#f[@]}" -ge 3 ] || continue
  [ "${f[0]}" = "tcp" ] && [ "${f[1]}" = "LISTEN" ] || continue
  port="${f[2]##*:}"
  case "$port" in
    ''|*[!0-9]*) continue ;;
  esac
  if [ -z "${seen[$port]+x}" ]; then
    seen["$port"]=1
    ports+=("$port")
  fi
done < "$ss_file"
total=0
unknown=0
if [ "${#ports[@]}" -gt 0 ]; then
  while IFS= read -r port; do
    key="$port/tcp"
    name="${svc[$key]:-unknown}"
    if [ "$name" = "unknown" ] && [ -z "${svc[$key]+x}" ]; then
      unknown=$((unknown + 1))
    fi
    total=$((total + 1))
    printf '%s %s\n' "$port" "$name"
  done < <(printf '%s\n' "${ports[@]}" | sort -n)
fi
printf 'listeners=%d unknown=%d\n' "$total" "$unknown"
