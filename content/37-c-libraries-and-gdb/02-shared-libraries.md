:::why "Build position-independent code, create a versioned .so with an soname, and let programs load it at runtime"

A **shared library** is a `.so` file loaded by the dynamic linker when a program starts or when `dlopen` is used. Multiple programs can map the same library code into memory, and updating the library updates every program that uses it (as long as the ABI stays compatible). Building one takes two steps. First compile each library source with `-fPIC` to produce **position-independent code** that can execute at any load address: `gcc -fPIC -c util.c -o util.o`. Then link the objects into a shared object with `-shared`: `gcc -shared -o libutil.so.1 util.o`. Forgetting `-fPIC` on some architectures causes relocation errors at link time or load time.

Shared libraries have names with version numbers and a **soname** (shared object name). The real file might be `libutil.so.1.2`, its soname recorded inside the library might be `libutil.so.1`, and a development symlink `libutil.so` points to the soname for the linker. Set the soname explicitly with `gcc -shared -Wl,-soname,libutil.so.1 -o libutil.so.1 util.o`; the dynamic linker stores that soname as a `NEEDED` entry in programs linked against it. Link a program with `gcc main.o -L. -lutil -o app`, which finds `libutil.so` (or `libutil.so.1` if no `.so` symlink). At runtime the loader searches standard directories, `LD_LIBRARY_PATH`, and rpath entries embedded with `-Wl,-rpath`; for local experiments `LD_LIBRARY_PATH=. ./app` is the quickest way to point it at the current directory.

```transcript
$ printf 'int triple(int n);\n' > util.h; printf '#include "util.h"\nint triple(int n) { return n * 3; }\n' > util.c; printf '#include <stdio.h>\n#include "util.h"\nint main(void) { printf("triple=%%d\\n", triple(4)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror -fPIC -c util.c -o util.o && gcc -shared -Wl,-soname,libutil.so.1 -o libutil.so.1 util.o && ln -s libutil.so.1 libutil.so && echo lib-built
lib-built
$ gcc -std=c11 -Wall -Wextra -Werror main.c -L. -lutil -o app_shared && LD_LIBRARY_PATH=. ./app_shared
triple=12
$ ldd ./app_shared | grep -c 'libutil.so.1'
1
```

`ldd` prints the shared libraries a program depends on and where the loader would find them; it is a diagnostic wrapper around the dynamic loader, so only run it on trusted binaries. If the program fails with "error while loading shared libraries", check that the soname it requests exists in a searched directory and that any development symlink points at the right version. Use `LD_LIBRARY_PATH` for temporary testing, not as a permanent installation mechanism; production packages install libraries in standard paths and configure the loader cache or rpath deliberately.
:::
