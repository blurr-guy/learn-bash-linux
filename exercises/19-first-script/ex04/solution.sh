#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then
  echo "usage: repeat.sh COUNT TEXT..." >&2
  exit 2
fi
if [ "$#" -lt 2 ]; then
  if [[ $1 =~ ^[0-9]+$ ]]; then
    echo "usage: repeat.sh COUNT TEXT..." >&2
  else
    printf 'repeat.sh: bad count: %s\n' "$1" >&2
  fi
  exit 2
fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then
  printf 'repeat.sh: bad count: %s\n' "$1" >&2
  exit 2
fi
count=$((10#$1))
if [ "$count" -lt 1 ] || [ "$count" -gt 10 ]; then
  printf 'repeat.sh: bad count: %s\n' "$1" >&2
  exit 2
fi
message="${*:2}"
for ((i = 1; i <= count; i++)); do
  printf '%s\n' "$message"
done
