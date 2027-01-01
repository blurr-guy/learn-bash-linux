#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ]; then echo "usage: string-join.sh SEP WORD..." >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/join.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    const char *sep = argv[1];
    size_t sep_len = strlen(sep);
    size_t total = 0;
    for (int i = 2; i < argc; i++) {
        total += strlen(argv[i]);
        if (i > 2) {
            total += sep_len;
        }
    }
    char *out = malloc(total + 1);
    if (!out) {
        return 1;
    }
    size_t pos = 0;
    for (int i = 2; i < argc; i++) {
        if (i > 2 && sep_len > 0) {
            memcpy(out + pos, sep, sep_len);
            pos += sep_len;
        }
        size_t len = strlen(argv[i]);
        memcpy(out + pos, argv[i], len);
        pos += len;
    }
    out[total] = '\0';
    printf("joined=%s len=%zu\n", out, total);
    free(out);
    out = NULL;
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/join.c" -o "$tmp/join"
"$tmp/join" "$@"
