#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: sort-lines.sh" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/sortlines.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static char *read_line(int *has_line) {
    size_t cap = 16;
    size_t len = 0;
    char *buf = malloc(cap);
    if (!buf) {
        *has_line = -1;
        return NULL;
    }
    int c;
    int any = 0;
    while ((c = getchar()) != EOF) {
        any = 1;
        if (c == '\n') {
            break;
        }
        if (len + 1 >= cap) {
            size_t next = cap * 2;
            char *tmp = realloc(buf, next);
            if (!tmp) {
                free(buf);
                *has_line = -1;
                return NULL;
            }
            buf = tmp;
            cap = next;
        }
        buf[len++] = (char)c;
    }
    if (!any) {
        free(buf);
        *has_line = 0;
        return NULL;
    }
    if (len > 0 && buf[len - 1] == '\r') {
        len--;
    }
    buf[len] = '\0';
    *has_line = 1;
    return buf;
}

static int cmp_lines(const void *a, const void *b) {
    const char *const *left = a;
    const char *const *right = b;
    return strcmp(*left, *right);
}

static void free_all(char **lines, size_t count) {
    for (size_t i = 0; i < count; i++) {
        free(lines[i]);
    }
    free(lines);
}

int main(void) {
    char **lines = NULL;
    size_t count = 0;
    size_t cap = 0;
    for (;;) {
        int has = 0;
        char *line = read_line(&has);
        if (has == 0) {
            break;
        }
        if (has < 0) {
            fprintf(stderr, "sort-lines: allocation failed\n");
            free_all(lines, count);
            return 1;
        }
        if (count == cap) {
            size_t next = cap == 0 ? 4 : cap * 2;
            char **tmp = realloc(lines, next * sizeof *tmp);
            if (!tmp) {
                free(line);
                fprintf(stderr, "sort-lines: allocation failed\n");
                free_all(lines, count);
                return 1;
            }
            lines = tmp;
            cap = next;
        }
        lines[count++] = line;
    }
    if (count > 1) {
        qsort(lines, count, sizeof *lines, cmp_lines);
    }
    printf("count=%zu\n", count);
    for (size_t i = 0; i < count; i++) {
        printf("line=%s\n", lines[i]);
    }
    free_all(lines, count);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/sortlines.c" -o "$tmp/sortlines"
"$tmp/sortlines"
