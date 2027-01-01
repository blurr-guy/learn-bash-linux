:::why "Avoid editor trap modes, skipped warnings and header duplication; review the minimal gcc command set"

Review these habits before moving on.

## Common mistakes

:::mistake "Typing code in vi command mode"
If random letters move the cursor or delete lines, you are in command mode. Press `Esc` to be sure, then `i` to insert. Save with `:wq` and discard with `:q!`.
:::

:::mistake "Compiling without strict warnings"
Default GCC accepts unused variables, format mismatches and suspicious conversions. Always compile with `-std=c11 -Wall -Wextra -Werror` and fix the first diagnostic.
:::

:::mistake "Forgetting to link every source file"
Compiling only `main.c` while calling a function defined in `add.c` produces an undefined reference at link time. List all `.c` files or compile them to `.o` and link them together.
:::

:::mistake "Including a .c file from another source file"
`#include "add.c"` duplicates definitions and breaks separate compilation. Include the header and compile both `.c` files.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Compile with strict warnings | `gcc -std=c11 -Wall -Wextra -Werror prog.c -o prog` |
| Preprocess only | `gcc -E -P prog.c` |
| Emit assembly | `gcc -S prog.c -o prog.s` |
| Compile to object | `gcc -c prog.c -o prog.o` |
| Link objects | `gcc main.o add.o -o app` |
| Syntax/warning check only | `gcc -std=c11 -Wall -Wextra -Werror -fsyntax-only prog.c` |
| Define a macro | `gcc -DLIMIT=5 prog.c -o prog` |
| Optimize | `gcc -O2 -std=c11 prog.c -o prog` |
| Run local executable | `./prog` |
| Read exit status | `./prog; echo "status=$?"` |

## Checkpoint answers

1. Preprocessing (`-E`) expands includes and macros; compilation (`-S`) makes assembly; assembly (`-c`) makes a `.o`; linking combines objects and libraries into an executable.
2. `-Wall -Wextra` enable warnings and `-Werror` turns warnings into errors so the build fails.
3. Quote the header in `#include "name.h"` so GCC searches the including file's directory; use an include guard to prevent double inclusion.
4. `main` returns an `int`; the shell sees it as the process exit status, typically 0 for success and non-zero for failure.
5. `-c` compiles to an object file without linking; `-o name` names the output.
6. `-DNAME=VALUE` defines a macro for that compilation without editing source.
7. `-fsyntax-only` runs preprocessing, parsing and warning checks without producing output files.
8. Pass `argc`/`argv` at runtime and quote `"$@"` in the wrapper; use `#define` defaults overridable with `-D` for compile-time settings.

:::
