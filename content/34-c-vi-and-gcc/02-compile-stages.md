:::why "Understanding GCC's four stages makes flags like -E, -S, -c and -o predictable instead of magic"

Calling `gcc hello.c -o hello` runs four stages in sequence. **Preprocessing** (`gcc -E`) handles `#include`, `#define` macros, comments and conditional compilation, producing expanded C. **Compilation** (`gcc -S`) translates preprocessed C into assembly for the target CPU. **Assembly** (`gcc -c`) turns assembly into a relocatable object file (`.o`) containing machine code plus a symbol table, but not final addresses for external functions. **Linking** combines object files with libraries such as the C standard library and resolves symbols into an executable. The driver runs all four when you give it a `.c` file directly.

Keeping the intermediate stages visible is a debugging superpower. `gcc -E -P file.c` prints preprocessed output without line markers, which shows exactly what a macro expanded to. `gcc -c` lets you compile translation units separately; later you can rebuild only changed files. `gcc main.o -o main` performs the link step. Use `-o NAME` at every stage to choose the output path; without it, the default is `a.out` for an executable, or a derived name such as `main.o` for `-c`.

```transcript
$ printf '#define FACTOR 3\nint value = FACTOR;\n' > macro.c; gcc -E -P macro.c
int value = 3;
$ printf '#include <stdio.h>\nint main(void) { puts("linked"); return 0; }\n' > main.c; gcc -std=c11 -c main.c -o main.o; test -s main.o && echo object-created
object-created
$ gcc main.o -o main && ./main
linked
$ gcc -std=c11 -S main.c -o main.s; test -s main.s && echo asm-created
asm-created
$ gcc -std=c11 -o app main.c && ./app
linked
```

Object files record defined and undefined symbols: for example `nm main.o` shows `T main` as a defined text symbol and `U puts` as undefined until the linker resolves it from libc. The linker is where "undefined reference" errors appear, often because you forgot to include another `.c` file or the right library with `-l`. Preprocessor errors such as missing headers happen earlier, at the `#include` line. Knowing which stage emits a message tells you where to look.
:::
