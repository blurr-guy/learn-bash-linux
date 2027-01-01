#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: stdin-stats.sh" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/stats.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    size_t cap = 4;
    size_t count = 0;
    long long *values = malloc(cap * sizeof *values);
    if (!values) {
        return 1;
    }
    long long value = 0;
    long long sum = 0;
    long long min = 0;
    long long max = 0;
    while (scanf("%lld", &value) == 1) {
        if (count == cap) {
            size_t next = cap * 2;
            long long *tmp = realloc(values, next * sizeof *tmp);
            if (!tmp) {
                free(values);
                return 1;
            }
            values = tmp;
            cap = next;
        }
        values[count++] = value;
        sum += value;
        if (count == 1 || value < min) min = value;
        if (count == 1 || value > max) max = value;
    }
    if (!feof(stdin)) {
        fprintf(stderr, "stdin-stats: invalid input\n");
        free(values);
        return 2;
    }
    printf("count=%zu sum=%lld min=%lld max=%lld\n", count, sum, min, max);
    free(values);
    values = NULL;
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/stats.c" -o "$tmp/stats"
"$tmp/stats"
