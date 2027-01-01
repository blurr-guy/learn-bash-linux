:::why "C strings are NUL-terminated byte arrays; allocate strlen+1 and prefer bounded copying"

A C string is a sequence of `char` ending with a null terminator `'\0'`. The length reported by `strlen` counts bytes before the terminator, so a copy of a string needs `strlen(s) + 1` bytes. Forgetting the `+1` produces a classic off-by-one overflow when copying or appending the terminator. UTF-8 text is a byte sequence: `strlen` counts bytes, not user-perceived characters, and a multi-byte code point may not fit in one `char`. Use `sizeof` for arrays whose size is known at compile time, and `strlen` for strings when allocating.

Unbounded functions such as `strcpy`, `strcat` and `sprintf` cannot know the destination's capacity and are a leading source of buffer overflows. Prefer `snprintf(dst, sizeof dst, "%s", src)`: it always NUL-terminates when the buffer size is greater than zero and returns the number of characters that *would* have been written, so a return value `>= size` signals truncation. When copying a known number of bytes into a heap block, `memcpy(dst, src, len + 1)` copies the terminator too, but only after you have verified the destination is large enough. When concatenating unknown strings, compute the total length first or grow a buffer with `realloc`, checking every step.

```transcript
$ printf '#include <stdio.h>\n#include <stdlib.h>\n#include <string.h>\nint main(int argc, char **argv) { const char *src = "hello"; const char *longer = argc > 1 ? argv[1] : "x"; size_t n = strlen(src); char *copy = malloc(n + 1); if (!copy) return 1; memcpy(copy, src, n + 1); char buf[5]; int wrote = snprintf(buf, sizeof buf, "%%s", longer); printf("copy=%%s len=%%zu wrote=%%d buf=%%s\\n", copy, strlen(copy), wrote, buf); free(copy); return 0; }\n' > str.c; gcc -std=c11 -Wall -Wextra -Werror str.c -o str && ./str abcdef
copy=hello len=5 wrote=6 buf=abcd
```

`snprintf` wrote four characters plus the terminator into the five-byte buffer and returned 6, the full length of `"abcdef"`; checking `wrote >= (int)sizeof buf` tells you the result was truncated so you can allocate a bigger buffer or report an error. If you need a mutable copy of a string, allocate `strlen(s) + 1`, copy the bytes including the terminator, and free the copy when done. Avoid returning pointers to local `char` arrays; allocate the result or accept a caller-provided destination buffer and its size.
:::
