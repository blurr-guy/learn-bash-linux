#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
usage() { echo "usage: summary.sh [-u|--upper] [-n N|--count N] [--] WORD..."; }
upper=0
raw=1
while [ "$#" -gt 0 ]; do
  case $1 in
    -u|--upper) upper=1; shift ;;
    -n|--count)
      if [ "$#" -lt 2 ]; then echo "summary.sh: --count needs N" >&2; exit 2; fi
      raw=$2; shift 2 ;;
    --count=*) raw=${1#*=}; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -?*) printf 'summary.sh: unknown option: %s\n' "$1" >&2; exit 2 ;;
    *) break ;;
  esac
done
if [ "$#" -eq 0 ]; then usage >&2; exit 2; fi
if ! [[ $raw =~ ^[0-9]+$ ]]; then printf 'summary.sh: bad count: %s\n' "$raw" >&2; exit 2; fi
count=$((10#$raw))
if [ "$count" -lt 1 ] || [ "$count" -gt 5 ]; then printf 'summary.sh: bad count: %s\n' "$raw" >&2; exit 2; fi
sentence="$*"
if [ "$upper" -eq 1 ]; then sentence=$(printf '%s' "$sentence" | tr '[:lower:]' '[:upper:]'); fi
for ((i = 1; i <= count; i++)); do
  printf '%d/%d: %s\n' "$i" "$count" "$sentence"
done
