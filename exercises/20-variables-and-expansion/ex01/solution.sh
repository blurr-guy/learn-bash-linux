#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: swap.sh A B" >&2
  exit 2
fi
a=$1
b=$2
tmp=$a
a=$b
b=$tmp
printf 'first=%s\nsecond=%s\n' "$a" "$b"
