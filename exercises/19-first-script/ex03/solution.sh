#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: require-two.sh A B" >&2
  exit 2
fi
if [ -z "$1" ] || [ -z "$2" ]; then
  echo "usage: require-two.sh A B" >&2
  exit 2
fi
printf 'A=%s B=%s\n' "$1" "$2"
