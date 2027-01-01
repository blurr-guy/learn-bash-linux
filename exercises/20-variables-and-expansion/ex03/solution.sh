#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then
  echo "usage: scope-demo.sh" >&2
  exit 2
fi
LEVEL=parent
bash -c 'printf "child1=%s\n" "${LEVEL:-unset}"'
export LEVEL=exported
bash -c 'printf "child2=%s\n" "${LEVEL:-unset}"'
LEVEL=one-shot bash -c 'printf "child3=%s\n" "${LEVEL:-unset}"'
printf 'parent=%s\n' "$LEVEL"
