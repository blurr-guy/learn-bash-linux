:::why "Control where headers, libraries and runtime objects come from; inspect symbols and dependencies with nm, readelf and ldd"

Compiling and linking use separate search paths. Headers are found via `#include` paths and `-I DIR`; libraries are found at link time via `-L DIR` and `-lNAME`, which searches for `libNAME.so` then `libNAME.a` in each directory; at runtime, shared libraries are found by the dynamic loader using rpath, `LD_LIBRARY_PATH`, the loader cache and system directories. Keep these three stages distinct when diagnosing "cannot find" errors: a missing header is a compiler error (`fatal error: foo.h: No such file or directory`), a missing library or unresolved symbol is a linker error (`undefined reference` or `cannot find -lfoo`), and a missing `.so` at startup is a loader error.

Inspection tools tell you what actually ended up in a binary. `nm` lists symbols: uppercase `T` means a defined text (code) symbol, `D`/`B`/`R` are initialized data, BSS and read-only data, and `U` means undefined (needed from elsewhere). `nm -g --defined-only file.o` filters to global definitions; `nm -u program` shows undefined symbols it imports. `readelf -d program` prints the dynamic section, including `NEEDED` entries for shared libraries and `RPATH`/`RUNPATH`; `readelf -d libfoo.so.1` shows its `SONAME`. `ldd program` summarizes the loader's resolution. Use `-Wl,-rpath,'$ORIGIN/lib'` to make a program find a library relative to its own location, or `-Wl,--as-needed` to avoid recording unused dependencies; keep build scripts explicit about which ones they need.

```transcript
$ printf 'int triple(int n);\n' > util.h; printf '#include "util.h"\nint triple(int n) { return n * 3; }\n' > util.c; printf '#include <stdio.h>\n#include "util.h"\nint main(void) { printf("triple=%%d\\n", triple(4)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror -c util.c -o util.o; gcc -std=c11 -Wall -Wextra -Werror -c main.c -o main.o; nm -g --defined-only util.o | awk '{print $2 " " $3}'
T triple
$ gcc main.o -o broken 2>/dev/null; echo "link-status=$?"
link-status=1
$ gcc main.o util.o -o app && ./app
triple=12
$ printf 'int alpha(int x) { return x + 1; }\nint beta(int x) { return x + 2; }\n' > syms.c; gcc -std=c11 -c syms.c -o syms.o; nm -g --defined-only syms.o | awk '{print $2 " " $3}' | LC_ALL=C sort -k2,2
T alpha
T beta
```

Notice that an object file can be compiled successfully even when it calls an undefined function; only the link step fails if no object or library supplies that symbol. Similarly, a program can link successfully against a shared library and still fail to start if the runtime loader cannot find the `.so` file. When debugging a build, check each stage separately: preprocess a file to confirm headers, compile to `.o` and inspect symbols with `nm`, link with explicit object and library paths, then inspect the executable with `readelf -d` and `ldd` before running it.
:::
