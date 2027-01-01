#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: compile-status.sh N" >&2; exit 2; fi
raw=$1
if [[ ! $raw =~ ^0*([0-9]{1,3})$ ]]; then echo "usage: compile-status.sh N" >&2; exit 2; fi
digits=${BASH_REMATCH[1]}
n=$((10#$digits))
if [ "$n" -gt 255 ]; then echo "usage: compile-status.sh N" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/status.c" <<EOF
int main(void) {
    return $n;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/status.c" -o "$tmp/status"
rc=0
"$tmp/status" || rc=$?
printf 'exit=%d\n' "$rc"
exit "$rc"
