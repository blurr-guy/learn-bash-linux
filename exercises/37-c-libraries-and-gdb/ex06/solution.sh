#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: dual-link.sh DIR" >&2; exit 2; fi
dir=$1
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'dual-link.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir/build" "$dir/lib" 2>/dev/null; then
  printf 'dual-link.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/api.h" <<'EOF'
#ifndef API_H
#define API_H
int api_value(int n);
#endif
EOF
cat > "$dir/api.c" <<'EOF'
#include "api.h"

int api_value(int n) { return n * 5 + 1; }
EOF
cat > "$dir/main.c" <<'EOF'
#include <stdio.h>
#include "api.h"

int main(void) {
    printf("%d\n", api_value(7));
    return 0;
}
EOF
if ! gcc -std=c11 -Wall -Wextra -Werror -I"$dir" -c "$dir/api.c" -o "$dir/build/api.o" 2>/dev/null \
  || ! ar rcs "$dir/lib/libapi.a" "$dir/build/api.o" 2>/dev/null \
  || ! gcc -std=c11 -Wall -Wextra -Werror -I"$dir" -c "$dir/main.c" -o "$dir/build/main_static.o" 2>/dev/null \
  || ! gcc "$dir/build/main_static.o" "$dir/lib/libapi.a" -o "$dir/app-static" 2>/dev/null \
  || ! gcc -std=c11 -Wall -Wextra -Werror -fPIC -I"$dir" -c "$dir/api.c" -o "$dir/build/api.pic.o" 2>/dev/null \
  || ! gcc -shared -Wl,-soname,libapi.so.1 -o "$dir/lib/libapi.so.1" "$dir/build/api.pic.o" 2>/dev/null \
  || ! ln -sf libapi.so.1 "$dir/lib/libapi.so" 2>/dev/null \
  || ! gcc -std=c11 -Wall -Wextra -Werror -I"$dir" -c "$dir/main.c" -o "$dir/build/main_shared.o" 2>/dev/null \
  || ! gcc "$dir/build/main_shared.o" -L"$dir/lib" -lapi -o "$dir/app-shared" 2>/dev/null; then
  printf 'dual-link.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
static_result=$("$dir/app-static")
shared_result=$(LD_LIBRARY_PATH="$dir/lib" "$dir/app-shared")
printf 'static=%s\nshared=%s\n' "$static_result" "$shared_result"
