#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ]; then echo "usage: shared-version.sh DIR MAJOR" >&2; exit 2; fi
dir=$1
raw=$2
if [[ ! $raw =~ ^0*([1-9])$ ]]; then echo "usage: shared-version.sh DIR MAJOR" >&2; exit 2; fi
major=$((10#${BASH_REMATCH[1]}))
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'shared-version.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir/include" "$dir/lib" "$dir/build" 2>/dev/null; then
  printf 'shared-version.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/include/calc.h" <<'EOF'
#ifndef CALC_H
#define CALC_H
int calc_magic(void);
#endif
EOF
cat > "$dir/calc.c" <<'EOF'
#include "calc.h"

int calc_magic(void) { return 42 + CALC_MAJOR; }
EOF
cat > "$dir/main.c" <<'EOF'
#include <stdio.h>
#include "calc.h"

int main(void) {
    printf("major=%d magic=%d\n", CALC_MAJOR, calc_magic());
    return 0;
}
EOF
if ! gcc -std=c11 -Wall -Wextra -Werror -fPIC -DCALC_MAJOR="$major" -I"$dir/include" -c "$dir/calc.c" -o "$dir/build/calc.o" 2>/dev/null \
  || ! gcc -shared -Wl,-soname,"libcalc.so.$major" -o "$dir/lib/libcalc.so.$major" "$dir/build/calc.o" 2>/dev/null \
  || ! ln -sf "libcalc.so.$major" "$dir/lib/libcalc.so" 2>/dev/null \
  || ! gcc -std=c11 -Wall -Wextra -Werror -DCALC_MAJOR="$major" -I"$dir/include" -c "$dir/main.c" -o "$dir/build/main.o" 2>/dev/null \
  || ! gcc "$dir/build/main.o" -L"$dir/lib" -lcalc -o "$dir/app" 2>/dev/null; then
  printf 'shared-version.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
LD_LIBRARY_PATH="$dir/lib" "$dir/app"
