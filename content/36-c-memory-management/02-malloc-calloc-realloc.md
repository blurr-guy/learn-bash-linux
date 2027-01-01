:::why "Allocate, grow and release dynamic arrays without leaks or loss of the original pointer"

`malloc(size)` reserves `size` bytes and returns an uninitialized block. `calloc(count, size)` reserves room for `count` elements of `size` bytes, zero-initializes every byte, and checks multiplication overflow; use it when you want deterministic zeros (for example an array of counters). `realloc(ptr, size)` returns a block of the requested size, preserving the contents up to the smaller of old and new sizes, and frees the old block on success. `free(ptr)` releases a block obtained from these functions; `free(NULL)` is a safe no-op. Every successful allocation must be freed exactly once.

The classic `realloc` bug is overwriting the only pointer to the old block on failure: `p = realloc(p, new_size);` If `realloc` returns `NULL`, the original `p` is still allocated, but you have just lost its address—a leak. Always store the result in a temporary: `T *tmp = realloc(p, new_size); if (!tmp) { /* p still valid */ } p = tmp;`. For growth, a common strategy is doubling capacity (1, 2, 4, 8, ...), which gives amortized constant-time appends. Track both `count` (used elements) and `capacity` (allocated slots); only reallocate when `count == capacity`. Multiplication sizes should be checked for overflow in production code, and `realloc(ptr, 0)` has implementation-defined behavior, so free explicitly when the new size is zero.

```transcript
$ printf '#include <stdio.h>\n#include <stdlib.h>\nint main(void) { int *values = malloc(2 * sizeof *values); if (!values) return 1; values[0] = 1; values[1] = 2; int *grown = realloc(values, 4 * sizeof *values); if (!grown) { free(values); return 1; } values = grown; values[2] = 3; values[3] = 4; int *zeros = calloc(3, sizeof *zeros); if (!zeros) { free(values); return 1; } int sum = 0; for (int i = 0; i < 4; i++) sum += values[i]; printf("sum=%%d zero=%%d third=%%d\\n", sum, zeros[0], zeros[2]); free(zeros); free(values); return 0; }\n' > dyn.c; gcc -std=c11 -Wall -Wextra -Werror dyn.c -o dyn && ./dyn
sum=10 zero=0 third=0
```

When allocation fails in the middle of building a structure, free everything allocated so far before returning an error. A common pattern is a single cleanup label or helper function that frees all owned pointers and sets them to `NULL`. Do not free pointers into the middle of an allocation (`free(p + 1)` is invalid), and do not mix allocators (memory from `malloc` is freed with `free`, never with `delete` or a custom pool's release function unless documented).
:::
