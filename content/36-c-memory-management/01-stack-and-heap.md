:::why "Know where variables live and how long they survive before you start allocating"

C gives you three main storage durations. **Automatic** variables declared inside a function live on the call stack: they are created when the block is entered and destroyed when it exits. **Static** variables (`static` inside a function or at file scope) live for the entire program. **Allocated** objects live on the heap from a successful `malloc`/`calloc`/`realloc` until you explicitly `free` them. Stack variables are fast and automatically cleaned up, but a pointer to a local variable becomes a dangling pointer as soon as its function returns. Heap objects survive the function that created them, which is why functions return pointers to allocated memory—and why someone must eventually free it.

Heap allocation takes a size in bytes and returns `void *`, or `NULL` if memory cannot be provided. Always request `n * sizeof *pointer` rather than hard-coding a type size, so the allocation stays correct if the element type changes. Check the return value before dereferencing. Once allocated, heap memory is uninitialized with `malloc`; reading it before writing gives indeterminate values. After `free(ptr)`, the pointer value is indeterminate—set it to `NULL` if it might be used again. Calling `free` on the same non-null pointer twice, dereferencing after free, or freeing a pointer not returned by an allocator are undefined behavior.

```transcript
$ printf '#include <stdio.h>\n#include <stdlib.h>\nint main(void) { int stack_value = 4; int *heap = malloc(sizeof *heap); if (!heap) return 1; *heap = 9; printf("stack=%%d heap=%%d sum=%%d\\n", stack_value, *heap, stack_value + *heap); free(heap); heap = NULL; return 0; }\n' > mem.c; gcc -std=c11 -Wall -Wextra -Werror mem.c -o mem && ./mem
stack=4 heap=9 sum=13
```

Prefer automatic storage for small, fixed-size values whose lifetime fits the current scope. Use the heap when the size is known only at runtime, when data must outlive the creating function, or when a structure is too large for the stack. Static storage is appropriate for constants and program-wide state but makes testing and thread safety harder. Every allocation needs one clear owner responsible for freeing it; design that ownership before writing code rather than adding `free` calls at random.
:::
