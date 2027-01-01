#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ] || [ -z "$1" ]; then echo "usage: create-calc.sh DIR [ARG...]" >&2; exit 2; fi
dir=$1
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'create-calc.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir" 2>/dev/null; then
  printf 'create-calc.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/calc.h" <<'EOF'
#ifndef CALC_H
#define CALC_H
long long calc_add(long long a, long long b);
long long calc_sub(long long a, long long b);
long long calc_mul(long long a, long long b);
#endif
EOF
cat > "$dir/calc.c" <<'EOF'
#include "calc.h"

long long calc_add(long long a, long long b) { return a + b; }
long long calc_sub(long long a, long long b) { return a - b; }
long long calc_mul(long long a, long long b) { return a * b; }
EOF
cat > "$dir/main.c" <<'EOF'
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "calc.h"

static int parse_num(const char *text, long long *out) {
    char *end = NULL;
    errno = 0;
    long long value = strtoll(text, &end, 10);
    if (errno == ERANGE || end == text || *end != '\0') {
        return 0;
    }
    *out = value;
    return 1;
}

static int usage(void) {
    fprintf(stderr, "calc: usage: calc add|sub|mul A B\n");
    return 2;
}

int main(int argc, char **argv) {
    long long a = 0, b = 0;
    if (argc != 4) {
        return usage();
    }
    if (!parse_num(argv[2], &a) || !parse_num(argv[3], &b)) {
        return usage();
    }
    if (strcmp(argv[1], "add") == 0) {
        printf("result=%lld\n", calc_add(a, b));
    } else if (strcmp(argv[1], "sub") == 0) {
        printf("result=%lld\n", calc_sub(a, b));
    } else if (strcmp(argv[1], "mul") == 0) {
        printf("result=%lld\n", calc_mul(a, b));
    } else {
        return usage();
    }
    return 0;
}
EOF
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror
TARGET := calc
OBJS := main.o calc.o

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^

%.o: %.c calc.h
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f $(TARGET) $(OBJS)

.PHONY: all clean
EOF
if ! make -s -C "$dir" >/dev/null 2>&1; then
  printf 'create-calc.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
shift
"$dir/calc" "$@"
