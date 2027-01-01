#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
printf 'count=%d\n' "$#"
for arg in "$@"; do
  q=${arg//\'/\'\\\'\'}
  printf "'%s'\n" "$q"
done
