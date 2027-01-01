#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
printf 'argc=%d\n' "$#"
i=0
for arg in "$@"; do
  i=$((i + 1))
  printf '%d:%s\n' "$i" "$arg"
done
