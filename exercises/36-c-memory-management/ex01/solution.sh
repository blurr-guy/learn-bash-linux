#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: alloc-squares.sh N" >&2; exit 2; fi
raw=$1
if [[ ! $raw =~ ^0*([0-9]{1,4})$ ]]; then echo "usage: alloc-squares.sh N" >&2; exit 2; fi
n=$((10#${BASH_REMATCH[1]}))
if [ "$n" -lt 1 ] || [ "$n" -gt 1000 ]; then echo "usage: alloc-squares.sh N" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/squares.c" <<EOF
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    int n = $n;
    int *values = malloc((size_t)n * sizeof *values);
    if (!values) {
        return 1;
    }
    long long sum = 0;
    for (int i = 0; i < n; i++) {
        long long square = (long long)(i + 1) * (long long)(i + 1);
        values[i] = (int)square;
        sum += square;
    }
    long long last = (long long)values[n - 1];
    printf("count=%d sum=%lld last=%lld\n", n, sum, last);
    free(values);
    values = NULL;
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/squares.c" -o "$tmp/squares"
"$tmp/squares"
