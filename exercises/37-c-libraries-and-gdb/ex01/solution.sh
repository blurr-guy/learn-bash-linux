#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ]; then echo "usage: build-static.sh DIR N" >&2; exit 2; fi
dir=$1
raw=$2
if [[ ! $raw =~ ^0*([0-9]{1,5})$ ]]; then echo "usage: build-static.sh DIR N" >&2; exit 2; fi
n=$((10#${BASH_REMATCH[1]}))
if [ "$n" -gt 10000 ]; then echo "usage: build-static.sh DIR N" >&2; exit 2; fi
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'build-static.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir/include" "$dir/lib" "$dir/build" 2>/dev/null; then
  printf 'build-static.sh: cannot create: %s\n' "$dir" >&2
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
cat > "$dir/main.c" <<EOF
#include <stdio.h>
#include "calc.h"

int main(void) {
    printf("square=%d\n", square($n));
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror -I"$dir/include" -c "$dir/calc.c" -o "$dir/build/calc.o"
ar rcs "$dir/lib/libcalc.a" "$dir/build/calc.o"
gcc -std=c11 -Wall -Wextra -Werror -I"$dir/include" -c "$dir/main.c" -o "$dir/build/main.o"
gcc "$dir/build/main.o" -L"$dir/lib" -lcalc -o "$dir/app"
"$dir/app"
