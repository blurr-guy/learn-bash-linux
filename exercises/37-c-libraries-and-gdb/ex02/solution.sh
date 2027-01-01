#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ]; then echo "usage: build-shared.sh DIR N" >&2; exit 2; fi
dir=$1
raw=$2
if [[ ! $raw =~ ^0*([0-9]{1,4})$ ]]; then echo "usage: build-shared.sh DIR N" >&2; exit 2; fi
n=$((10#${BASH_REMATCH[1]}))
if [ "$n" -gt 1000 ]; then echo "usage: build-shared.sh DIR N" >&2; exit 2; fi
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'build-shared.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir/include" "$dir/lib" "$dir/build" 2>/dev/null; then
  printf 'build-shared.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/include/calc.h" <<'EOF'
#ifndef CALC_H
#define CALC_H
int square(int n);
#endif
EOF
cat > "$dir/calc.c" <<'EOF'
#include "calc.h"

int square(int n) { return n * n; }
EOF
cat > "$dir/main.c" <<'EOF'
#include <stdio.h>
#include "calc.h"

#ifndef VALUE
#define VALUE 0
#endif

int main(void) {
    printf("square=%d\n", square(VALUE));
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror -fPIC -I"$dir/include" -c "$dir/calc.c" -o "$dir/build/calc.o"
gcc -shared -Wl,-soname,libcalc.so.1 -o "$dir/lib/libcalc.so.1" "$dir/build/calc.o"
ln -sf libcalc.so.1 "$dir/lib/libcalc.so"
gcc -std=c11 -Wall -Wextra -Werror -DVALUE="$n" -I"$dir/include" -c "$dir/main.c" -o "$dir/build/main.o"
gcc "$dir/build/main.o" -L"$dir/lib" -lcalc -o "$dir/app"
LD_LIBRARY_PATH="$dir/lib" "$dir/app"
