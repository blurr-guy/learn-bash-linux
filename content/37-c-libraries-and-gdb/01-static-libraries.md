:::why "Package reusable object files into an archive and link it into programs that carry the code inside the executable"

A **static library** is an archive of object files with the `.a` extension (for "archive"). The tool `ar` creates and inspects these archives: `ar rcs libutil.a util.o` creates or updates the archive `libutil.a`, adding the object file `util.o` with a symbol index (`s`) so the linker can look up symbols quickly. `ar t libutil.a` lists member object names, `ar x` extracts them, and `ar r` replaces members. The archive is not linked into an executable by itself; it is simply a bag of `.o` files.

To use a static library, compile your code against its header, then link the object files with the archive. The conventional command is `gcc main.o -L. -lutil -o app`: `-L.` adds the current directory to the library search path, and `-lutil` asks the linker for `libutil.a` (or a shared `libutil.so` if one is found first). Link order matters: put object files that reference library symbols before the library on the command line, because the linker scans left to right and only pulls in archive members that satisfy currently unresolved symbols. If you pass `libutil.a` before `main.o`, the reference is not yet known and the link can fail with undefined references.

```transcript
$ printf 'int triple(int n);\n' > util.h; printf '#include "util.h"\nint triple(int n) { return n * 3; }\n' > util.c; printf '#include <stdio.h>\n#include "util.h"\nint main(void) { printf("triple=%%d\\n", triple(4)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror -c util.c -o util.o && gcc -std=c11 -Wall -Wextra -Werror -c main.c -o main.o && ar rcs libutil.a util.o && ar t libutil.a
util.o
$ gcc main.o -L. -lutil -o app && ./app
triple=12
```

Static linking copies the needed archive members into the final executable, so the program has no runtime dependency on `libutil.a`. That makes deployment simple and startup predictable, but every executable carries its own copy of the library code, and fixing a bug in the library requires relinking each program. Static archives are also convenient for small internal helper libraries and for environments where shared library loading is restricted. Always ship the matching header alongside the archive and keep the archive updated when objects change.
:::
