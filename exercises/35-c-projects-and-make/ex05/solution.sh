#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: rebuild-demo.sh DIR" >&2; exit 2; fi
dir=$1
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'rebuild-demo.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir" 2>/dev/null; then
  printf 'rebuild-demo.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/shared.h" <<'EOF'
#ifndef SHARED_H
#define SHARED_H
#define BASE 10
#endif
EOF
cat > "$dir/alpha.c" <<'EOF'
#include "shared.h"
int alpha(void) { return BASE + 1; }
EOF
cat > "$dir/beta.c" <<'EOF'
#include "shared.h"
int beta(void) { return BASE + 2; }
EOF
cat > "$dir/main.c" <<'EOF'
#include <stdio.h>

int alpha(void);
int beta(void);

int main(void) {
    int a = alpha();
    int b = beta();
    printf("alpha=%d beta=%d total=%d\n", a, b, a + b);
    return 0;
}
EOF
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror
OBJS := main.o alpha.o beta.o

app: $(OBJS)
	@echo link $@
	$(CC) $(CFLAGS) -o $@ $^

%.o: %.c shared.h
	@echo compile $@
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f app $(OBJS)

.PHONY: clean
EOF
if ! make -s -C "$dir"; then
  printf 'rebuild-demo.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/app"
cat > "$dir/shared.h" <<'EOF'
#ifndef SHARED_H
#define SHARED_H
#define BASE 20
#endif
EOF
sleep 1
touch -- "$dir/shared.h"
if ! make -s -C "$dir"; then
  printf 'rebuild-demo.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/app"
