#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: check-script.sh FILE" >&2
  exit 2
fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then
  printf 'check-script.sh: cannot read: %s\n' "$1" >&2
  exit 1
fi
first=
IFS= read -r first < "$1" || true
case $first in
  '#!'*bash*) echo "shebang=ok" ;;
  '#!'*) echo "shebang=other" ;;
  *) echo "shebang=missing" ;;
esac
if bash -n "$1" 2>/dev/null; then
  echo "syntax=ok"
else
  echo "syntax=error"
  exit 1
fi
