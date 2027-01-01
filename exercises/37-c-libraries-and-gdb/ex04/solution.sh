#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: library-project.sh DIR" >&2; exit 2; fi
dir=$1
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'library-project.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir/include" "$dir/src" "$dir/build" 2>/dev/null; then
  printf 'library-project.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/include/report.h" <<'EOF'
#ifndef REPORT_H
#define REPORT_H
#include <stddef.h>

long long report_sum(const int *values, size_t n);
int report_max(const int *values, size_t n);
#endif
EOF
cat > "$dir/src/report.c" <<'EOF'
#include "report.h"

long long report_sum(const int *values, size_t n) {
    long long total = 0;
    for (size_t i = 0; i < n; i++) {
        total += values[i];
    }
    return total;
}

int report_max(const int *values, size_t n) {
    int best = values[0];
    for (size_t i = 1; i < n; i++) {
        if (values[i] > best) {
            best = values[i];
        }
    }
    return best;
}
EOF
cat > "$dir/src/main.c" <<'EOF'
#include <stdio.h>
#include "report.h"

int main(void) {
    const int values[] = {4, 8, 15, 16, 23, 42};
    size_t n = sizeof values / sizeof values[0];
    printf("count=%zu sum=%lld max=%d\n", n, report_sum(values, n), report_max(values, n));
    return 0;
}
EOF
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror
AR ?= ar
ARFLAGS := rcs
TARGET := app
LIB := lib/libreport.a

all: $(TARGET)

$(LIB): build/report.o | lib
	$(AR) $(ARFLAGS) $@ $<

$(TARGET): build/main.o $(LIB)
	$(CC) $(CFLAGS) -o $@ build/main.o -Llib -lreport

build/%.o: src/%.c include/report.h | build
	$(CC) $(CFLAGS) -Iinclude -c -o $@ $<

build lib:
	mkdir -p $@

clean:
	rm -f $(TARGET) $(LIB) build/report.o build/main.o

.PHONY: all clean
EOF
if ! make -s -C "$dir" >/dev/null 2>&1; then
  printf 'library-project.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/app"
