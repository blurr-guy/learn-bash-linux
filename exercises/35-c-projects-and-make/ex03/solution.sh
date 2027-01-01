#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ] || [ -z "$1" ]; then echo "usage: multi-build.sh DIR [ARG...]" >&2; exit 2; fi
dir=$1
shift
if [ ! -d "$dir" ] || [ ! -f "$dir/main.c" ] || [ ! -f "$dir/util.c" ] || [ ! -f "$dir/util.h" ]; then
  printf 'multi-build.sh: missing project: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror
TARGET := calc
OBJS := main.o util.o

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $^

%.o: %.c util.h
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f $(TARGET) $(OBJS)

.PHONY: all clean
EOF
if ! make -s -C "$dir" >/dev/null 2>&1; then
  printf 'multi-build.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/calc" "$@"
