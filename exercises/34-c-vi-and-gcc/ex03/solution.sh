#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "usage: sum-args.sh N..." >&2; exit 2; fi
for arg in "$@"; do
  if [[ ! $arg =~ ^-?[0-9]+$ ]]; then
    printf 'sum-args.sh: invalid number: %s\n' "$arg" >&2
    exit 2
  fi
done
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/sum.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    long long total = 0;
    for (int i = 1; i < argc; i++) {
        total += strtoll(argv[i], NULL, 10);
    }
    printf("sum=%lld\ncount=%d\n", total, argc - 1);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/sum.c" -o "$tmp/sum"
"$tmp/sum" "$@"
