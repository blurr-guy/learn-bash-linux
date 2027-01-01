:::why "Declare shared interfaces in headers, guard them against double inclusion, and compile several translation units together"

As programs grow, split code across `.c` files. A **header** (`.h`) declares interfaces—function prototypes, types, constants and macros—while a `.c` file defines the implementation. Use `#include "add.h"` with double quotes for your own headers: GCC searches the directory of the including file first, then the include path. Angle brackets `#include <stdio.h>` search system include directories. Every header should have an **include guard** or `#pragma once` so including it twice in one translation unit does not redeclare types:

```c
#ifndef ADD_H
#define ADD_H
int add(int a, int b);
#endif
```

Function prototypes tell the compiler the argument and return types before the function is called, enabling type checking. The linker later resolves the call in `main.c` to the definition in `add.c`. Compile both source files in one command (`gcc main.c add.c -o app`) or compile them separately to `.o` files and link. Never `#include` a `.c` file: that duplicates definitions and breaks separate compilation.

Macros defined with `#define` are handled by the preprocessor before the compiler sees code. Use them for compile-time constants and conditional compilation, not as function replacements with side effects. `#ifndef LIMIT` / `#define LIMIT 2` / `#endif` gives a default that the command line can override with `-DLIMIT=5`, which is useful for configurable builds and tests.

```transcript
$ printf 'int add(int a, int b);\n' > add.h; printf '#include "add.h"\nint add(int a, int b) { return a + b; }\n' > add.c; printf '#include <stdio.h>\n#include "add.h"\nint main(void) { printf("sum=%%d\\n", add(2, 3)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror main.c add.c -o app && ./app
sum=5
$ printf '#include <stdio.h>\n#ifndef LIMIT\n#define LIMIT 2\n#endif\nint main(void) { printf("limit=%%d\\n", LIMIT); return 0; }\n' > limit.c; gcc -std=c11 -DLIMIT=5 limit.c -o limit && ./limit
limit=5
```

A clean header is self-contained: it includes the standard headers it needs and can be included first by any `.c` file without errors. Keep names in headers prefixed by the module or library name to avoid linker collisions. When a prototype changes, recompile every `.c` file that includes the header; that is exactly the dependency tracking a Makefile later automates.
:::
