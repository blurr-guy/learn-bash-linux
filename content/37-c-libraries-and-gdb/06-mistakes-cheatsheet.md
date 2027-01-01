:::why "Linking order, missing -fPIC, runtime library lookup and debugging optimized code are the usual library pitfalls"

Review these failure modes before building or consuming libraries.

## Common mistakes

:::mistake "Putting the library before the object file"
The linker scans left to right: `gcc -lfoo main.o` fails when `main.o` needs symbols from `libfoo.a`. Put objects first, then libraries (`gcc main.o -lfoo`).
:::

:::mistake "Forgetting -fPIC for shared libraries"
Compiling library objects without `-fPIC` causes relocation errors or runtime crashes when linked into a `.so`. Recompile library sources with `-fPIC` before `gcc -shared`.
:::

:::mistake "Executable cannot find its shared library"
Linking succeeded because the development symlink `libfoo.so` existed, but running fails because the loader searches different paths. Point `LD_LIBRARY_PATH` at the directory for tests, install the versioned `.so` into a standard path, or embed an rpath deliberately.
:::

:::mistake "Debugging optimized or stripped code"
Without `-g -O0`, gdb cannot map lines and values cleanly. Build a debug configuration for investigation and keep release flags separate.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Compile object for archive | `gcc -std=c11 -Wall -Wextra -Werror -c foo.c -o foo.o` |
| Create static library | `ar rcs libfoo.a foo.o` |
| List archive members | `ar t libfoo.a` |
| Compile PIC object | `gcc -fPIC -c foo.c -o foo.o` |
| Create shared library with soname | `gcc -shared -Wl,-soname,libfoo.so.1 -o libfoo.so.1 foo.o` |
| Development symlink | `ln -s libfoo.so.1 libfoo.so` |
| Link with search path and library | `gcc main.o -Ldir -lfoo -o app` |
| Run with local shared library | `LD_LIBRARY_PATH=dir ./app` |
| Defined global symbols | `nm -g --defined-only foo.o` |
| Dynamic dependencies / soname | `readelf -d app` / `readelf -d libfoo.so.1` |
| Runtime library resolution | `ldd ./app` |
| Debug compile | `gcc -std=c11 -Wall -Wextra -Werror -g -O0 prog.c -o prog` |
| Essential gdb commands | `break main`, `run`, `next`, `step`, `print x`, `bt`, `continue`, `quit` |

## Checkpoint answers

1. `ar rcs libfoo.a foo.o` creates (or updates) the static archive with a symbol index.
2. `-fPIC` produces position-independent code so the object can be linked into a shared library.
3. `-Ldir` adds a library search directory; `-lfoo` names `libfoo.so` or `libfoo.a` to link.
4. Put objects that use the library before the `-lfoo` option because the linker resolves symbols left to right.
5. The soname is the versioned name recorded inside the shared library and stored as a `NEEDED` entry in programs; `readelf -d libfoo.so.1` shows the `SONAME`.
6. `LD_LIBRARY_PATH=dir` makes the loader search `dir` at runtime for local tests; production installs use standard paths, the loader cache or explicit rpath.
7. `nm` lists symbols and types (`T` defined text, `U` undefined); `readelf -d` shows dynamic dependencies and soname; `ldd` shows loader resolution.
8. Compile with `-g -O0`, set a breakpoint with `break main`, `run`, step with `next`/`step`, inspect with `print` and `bt`, and `continue` or `quit`. When gdb is absent, use debug prints, assertions and sanitizers.

:::
