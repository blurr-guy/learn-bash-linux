:::why "Split real C programs into headers and sources with a predictable layout and compile them reproducibly"

A small C project is easier to reason about when declarations and definitions live in different files. Put public declarations in headers (`include/mathx.h`), implementation in source files (`src/mathx.c`), and the program entry point in `src/main.c`. A header declares what callers need—function prototypes, types, constants—and source files define the behavior. Headers should be self-contained: include the standard headers they depend on, and wrap declarations in an include guard (`#ifndef MATHX_H` / `#define MATHX_H` / `#endif`) so repeated inclusion is harmless.

When headers live in a subdirectory, tell the compiler where to find them with `-I DIRECTORY`. `#include "mathx.h"` with double quotes searches the including file's directory and the `-I` paths, while `#include <stdio.h>` searches system headers. Keep the same compile command for every build—`gcc -std=c11 -Wall -Wextra -Werror -Iinclude src/main.c src/mathx.c -o app`—so builds are reproducible and warnings cannot slip past. A simple layout such as `include/` plus `src/` scales naturally; larger projects add `build/` for generated objects and `tests/` for checks.

```transcript
$ mkdir -p include src; printf '#ifndef MATHX_H\n#define MATHX_H\nint triple(int n);\n#endif\n' > include/mathx.h; printf '#include "mathx.h"\nint triple(int n) { return n * 3; }\n' > src/mathx.c; printf '#include <stdio.h>\n#include "mathx.h"\nint main(void) { printf("triple=%%d\\n", triple(4)); return 0; }\n' > src/main.c; gcc -std=c11 -Wall -Wextra -Werror -Iinclude src/main.c src/mathx.c -o app && ./app
triple=12
```

Keep one clear responsibility per source file and avoid hidden global state; that makes separate compilation and later linking straightforward. Never `#include` a `.c` file, and never rely on GCC searching `include/` without `-I`—pass the path explicitly in the build command or Makefile. When a header is renamed, update both the `#include` directives and the include path flags.
:::
