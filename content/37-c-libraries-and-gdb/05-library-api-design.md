:::why "Design headers as a public contract, keep symbol names clean and preserve binary compatibility across library versions"

A library's header is its public contract. Declare only what callers need: function prototypes, public types and constants. Prefix public symbols with the library name (`vec_push`, `vec_free`, `strbuf_append`) so they do not collide with other libraries in the same program, and avoid exposing internal helper functions in headers. Opaque types are a useful technique: forward-declare `typedef struct Vec Vec;` in the header, define `struct Vec` in the `.c` file, and provide constructor/destructor functions. Callers can hold pointers to `Vec` without depending on its layout, so you can change fields later without recompiling callers—provided the functions keep working.

For shared libraries, the **ABI** (application binary interface) covers symbol names, calling conventions, struct layouts and sizes passed across the boundary. Changing a function signature, removing a symbol, or changing a public struct layout breaks existing binaries even if source code recompiles. Shared library versioning handles this: bump the major version in the soname (for example `libfoo.so.1` to `libfoo.so.2`) when the ABI changes incompatibly, while minor fixes keep the same soname so old programs pick up the compatible library. Use `readelf -d` to verify soname and dependency entries, and `nm -D --defined-only libfoo.so.1` to list exported dynamic symbols. Keep build flags in variables, include paths consistent (`-Iinclude`), and library names in `-Ldir -lname` form; avoid hard-coded absolute paths in source or binaries that need to move between machines.

```transcript
$ mkdir -p include build lib; printf 'int square(int n);\n' > include/api.h; printf '#include "api.h"\nint square(int n) { return n * n; }\n' > api.c; printf '#include <stdio.h>\n#include "api.h"\nint main(void) { printf("square=%%d\\n", square(6)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror -Iinclude -c api.c -o build/api.o && gcc -std=c11 -Wall -Wextra -Werror -Iinclude -c main.c -o build/main.o && ar rcs lib/libapi.a build/api.o && ar t lib/libapi.a
api.o
$ gcc build/main.o -Llib -lapi -o app && ./app
square=36
$ nm -g --defined-only build/api.o | awk '{print $2 " " $3}'
T square
```

Keep the static and shared variants built from the same source and header so their behaviour matches; compile `-fPIC` for the shared object and link tests against whichever variant you ship. Document ownership rules for any pointer a library returns or accepts (who frees it, how long it stays valid), because C does not encode that in types. In scripts, treat compiler and linker flags as part of the interface too: a consistent `-std=c11 -Wall -Wextra -Werror` baseline catches API misuse early, and `-I`, `-L` and `-l` options keep projects relocatable.
:::
