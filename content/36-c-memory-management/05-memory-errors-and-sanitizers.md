:::why "Recognise leaks, use-after-free and out-of-bounds access, and use compiler sanitizers to catch them early"

Memory bugs in C often appear harmless in small tests and crash or corrupt data later. A **leak** is allocated memory that is no longer reachable and never freed. A **double free** releases the same block twice and corrupts the allocator's bookkeeping. **Use-after-free** dereferences a pointer after its block was released; the memory may already be reused for something else. **Out-of-bounds** access reads or writes before the start or past the end of an allocation. Reading uninitialized `malloc` memory yields indeterminate values, and signed integer overflow is undefined behavior. These mistakes may not trigger a compiler warning because the compiler cannot always see runtime pointer values.

Sanitizers instrument the program to detect many of these errors at runtime. With GCC or Clang, compile with `-fsanitize=address,undefined -g` during development and testing. AddressSanitizer checks heap and stack accesses, use-after-free, double free and leaks at exit; UndefinedBehaviorSanitizer reports signed overflow, invalid shifts and similar issues. The instrumented binary is slower and uses more memory than a release build, so keep sanitizer flags in a debug/test configuration rather than production. A clean sanitizer run is strong evidence, but it is not a proof: sanitizers only observe paths the program actually executes, and not every platform or compiler supports every sanitizer.

```transcript
$ printf '#include <stdio.h>\n#include <stdlib.h>\nint main(void) { int *p = calloc(3, sizeof *p); if (!p) return 1; for (int i = 0; i < 3; i++) p[i] = i + 1; printf("sum=%%d\\n", p[0] + p[1] + p[2]); free(p); p = NULL; return 0; }\n' > safe.c; gcc -std=c11 -Wall -Wextra -Werror -g -fsanitize=address,undefined safe.c -o safe && ./safe
sum=6
```

Setting a pointer to `NULL` immediately after `free` makes accidental second frees harmless (`free(NULL)` does nothing) and turns a use-after-free into a null dereference that usually crashes at the right place. For arrays of pointers, free each owned element before freeing the array itself, and for error paths use a consistent cleanup order. If AddressSanitizer is unavailable on your toolchain, you can still compile with `-g -O0` and use careful code review, small test cases and tools such as `valgrind` when installed; this lab avoids requiring tools that may be missing.
:::
