#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: run-count.sh" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/count.c" <<'EOF'
#include <ctype.h>
#include <stdio.h>

int main(void) {
    unsigned long long lines = 0, words = 0, chars = 0;
    int in_word = 0;
    int c;
    while ((c = getchar()) != EOF) {
        chars++;
        if (c == '\n') {
            lines++;
        }
        if (isspace((unsigned char)c)) {
            in_word = 0;
        } else if (!in_word) {
            in_word = 1;
            words++;
        }
    }
    printf("lines=%llu words=%llu chars=%llu\n", lines, words, chars);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/count.c" -o "$tmp/count"
"$tmp/count"
