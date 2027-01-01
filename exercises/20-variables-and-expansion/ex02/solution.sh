#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: split-report.sh TEXT" >&2
  exit 2
fi
text=$1
set -f
n=0
for _ in $text; do
  n=$((n + 1))
done
q=0
# shellcheck disable=SC2066
for _ in "$text"; do
  q=$((q + 1))
done
printf 'raw=%s\nunquoted=%d\nquoted=%d\n' "$text" "$n" "$q"
