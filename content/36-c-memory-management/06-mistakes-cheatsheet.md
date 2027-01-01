:::why "Repeated allocation errors, missing NULL checks and broken cleanup paths cause most C memory bugs"

Review these habits before writing heap code.

## Common mistakes

:::mistake "Not checking malloc or calloc"
Dereferencing `NULL` crashes. Check the returned pointer and free any resources already acquired before returning an error.
:::

:::mistake "Overwriting the pointer with realloc"
`p = realloc(p, n)` leaks the original block when realloc fails. Store the result in a temporary pointer and assign back only on success.
:::

:::mistake "Forgetting the NUL terminator"
A copy of a string needs `strlen(s) + 1` bytes. Prefer `snprintf` for bounded formatting and always verify buffer capacities.
:::

:::mistake "Double free and use-after-free"
Free each allocation once and set owning pointers to `NULL` after freeing. Keep ownership clear, especially in structs that own nested pointers.
:::

## Cheat sheet

| Task | C code / option |
|---|---|
| Allocate uninitialized block | `int *p = malloc(n * sizeof *p);` |
| Allocate zeroed block | `int *p = calloc(n, sizeof *p);` |
| Check allocation | `if (!p) { /* handle */ }` |
| Grow preserving data | `int *tmp = realloc(p, m * sizeof *p); if (!tmp) { ... } p = tmp;` |
| Release memory | `free(p); p = NULL;` |
| String copy length | `strlen(s) + 1` bytes |
| Bounded format | `snprintf(buf, sizeof buf, "%s", s)` |
| Build and run with sanitizers | `gcc -std=c11 -g -fsanitize=address,undefined prog.c -o prog && ./prog` |
| Safe compile baseline | `gcc -std=c11 -Wall -Wextra -Werror prog.c -o prog` |

## Checkpoint answers

1. `malloc` leaves bytes uninitialized; `calloc(count, size)` zero-initializes the allocation and checks multiplication overflow.
2. `free(ptr)` returns a block to the allocator; `free(NULL)` is a no-op, while freeing a non-null pointer twice is undefined behavior.
3. On failure `realloc` returns `NULL` and leaves the original block valid. Assign to a temporary first so the original pointer is not lost.
4. A string of length `strlen(s)` needs `strlen(s) + 1` bytes to include the terminating `'\0'`.
5. Use `snprintf` with the destination size; a return value `>= size` signals truncation.
6. Setting the pointer to `NULL` after `free` prevents accidental double free and makes stale uses fail visibly.
7. AddressSanitizer catches heap/stack out-of-bounds, use-after-free, double free and leaks; UndefinedBehaviorSanitizer catches constructs like signed overflow. They only cover executed paths.
8. Free nested owned allocations first, then the containing array or struct; on error paths free everything allocated so far in a consistent cleanup block.

:::
