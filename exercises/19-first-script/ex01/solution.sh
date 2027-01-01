#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "usage: hello.sh NAME" >&2
  exit 2
fi
printf 'Hello, %s!\n' "$1"
