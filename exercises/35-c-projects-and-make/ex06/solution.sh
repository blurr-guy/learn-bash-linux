#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then echo "usage: build-deps.sh SRC_DIR BUILD_DIR" >&2; exit 2; fi
src=$1
build=$2
if [ ! -d "$src" ]; then
  printf 'build-deps.sh: no C sources: %s\n' "$src" >&2
  exit 1
fi
if [ -e "$build" ] && [ ! -d "$build" ]; then
  printf 'build-deps.sh: not a directory: %s\n' "$build" >&2
  exit 1
fi
mapfile -t files < <(find "$src" -maxdepth 1 -type f -name '*.c' -print | LC_ALL=C sort)
if [ "${#files[@]}" -eq 0 ]; then
  printf 'build-deps.sh: no C sources: %s\n' "$src" >&2
  exit 1
fi
if ! mkdir -p -- "$build" 2>/dev/null; then
  printf 'build-deps.sh: cannot create: %s\n' "$build" >&2
  exit 1
fi
src_abs=$(cd "$src" && pwd)
build_abs=$(cd "$build" && pwd)
sources=""
objects=""
for f in "${files[@]}"; do
  b=$(basename -- "$f")
  stem=${b%.c}
  sources="$sources $src_abs/$b"
  objects="$objects $build_abs/$stem.o"
done
sources=${sources# }
objects=${objects# }
cat > "$build_abs/Makefile" <<EOF
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror
SRC_DIR := $src_abs
BUILD_DIR := $build_abs
SOURCES := $sources
OBJECTS := $objects
DEPS := \$(OBJECTS:.o=.d)
TARGET := $build_abs/app

all: \$(TARGET)

\$(TARGET): \$(OBJECTS)
	\$(CC) \$(CFLAGS) -o \$@ \$^

\$(BUILD_DIR)/%.o: \$(SRC_DIR)/%.c | \$(BUILD_DIR)
	\$(CC) \$(CFLAGS) -MMD -MP -c -o \$@ \$<

\$(BUILD_DIR):
	mkdir -p \$@

clean:
	rm -f \$(TARGET) \$(OBJECTS) \$(DEPS)

-include \$(DEPS)

.PHONY: all clean
EOF
if ! make -s -C "$build_abs" >/dev/null 2>&1; then
  printf 'build-deps.sh: build failed\n' >&2
  exit 1
fi
"$build_abs/app"
