#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: vector-report.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  printf 'vector-report.sh: cannot read: %s\n' "$file" >&2
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/report.c" <<'EOF'
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char name[32];
    long long value;
} Item;

static int valid_name(const char *name) {
    if (name[0] == '\0') {
        return 0;
    }
    for (const unsigned char *p = (const unsigned char *)name; *p != '\0'; p++) {
        if (!(isalnum(*p) || *p == '_' || *p == '-')) {
            return 0;
        }
    }
    return 1;
}

static int cmp_items(const void *a, const void *b) {
    const Item *left = a;
    const Item *right = b;
    return strcmp(left->name, right->name);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        return 2;
    }
    FILE *fp = fopen(argv[1], "r");
    if (!fp) {
        return 1;
    }
    size_t cap = 4;
    size_t count = 0;
    Item *items = malloc(cap * sizeof *items);
    if (!items) {
        fclose(fp);
        return 1;
    }
    char line[512];
    int lineno = 0;
    int status = 0;
    while (fgets(line, sizeof line, fp) != NULL) {
        lineno++;
        size_t len = strlen(line);
        if (len > 0 && line[len - 1] == '\n') {
            line[--len] = '\0';
        }
        if (len > 0 && line[len - 1] == '\r') {
            line[--len] = '\0';
        }
        if (line[0] == '\0' || line[0] == '#') {
            continue;
        }
        char name[32];
        char extra = '\0';
        long long value = 0;
        if (sscanf(line, "%31s %lld %c", name, &value, &extra) != 2 || !valid_name(name)) {
            fprintf(stderr, "vector-report.sh: bad line %d: %s\n", lineno, line);
            status = 2;
            break;
        }
        if (count == cap) {
            size_t next = cap * 2;
            Item *tmp = realloc(items, next * sizeof *tmp);
            if (!tmp) {
                status = 1;
                break;
            }
            items = tmp;
            cap = next;
        }
        snprintf(items[count].name, sizeof items[count].name, "%s", name);
        items[count].value = value;
        count++;
    }
    fclose(fp);
    if (status == 0) {
        if (count > 1) {
            qsort(items, count, sizeof *items, cmp_items);
        }
        long long total = 0;
        for (size_t i = 0; i < count; i++) {
            printf("item %s value=%lld\n", items[i].name, items[i].value);
            total += items[i].value;
        }
        printf("count=%zu total=%lld\n", count, total);
    }
    free(items);
    items = NULL;
    return status;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/report.c" -o "$tmp/report"
"$tmp/report" "$file"
