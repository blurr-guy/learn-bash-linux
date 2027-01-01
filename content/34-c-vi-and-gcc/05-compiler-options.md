:::why "Choose language standard, optimization and output names deliberately; pass arguments through argv rather than baking them into source"

GCC accepts `-std=c11` (or `-std=c17`, `-std=c99`) to choose the language dialect, `-O0`/`-O1`/`-O2`/`-Os` to select optimization level, `-g` to include debug information, `-I DIR` to add an include search path, `-L DIR` to add a library search path, `-l NAME` to link a library and `-D NAME=VALUE` to define a preprocessor macro. Use `-Wl,` to pass options to the linker. Compiler options are order-sensitive in some cases: library flags (`-l`) belong after the object or source files that need them, and `-o NAME` applies to the final output.

Programs should take runtime input through `main(int argc, char **argv)` rather than requiring edits and recompilation. `argc` is the number of arguments including the program name at `argv[0]`; user arguments start at `argv[1]`, and `argv[argc]` is a null pointer. Validate argument count and parse numeric strings with `strtol`/`strtoll` rather than trusting input. Keeping compile-time configuration in `-D` macros and runtime input in `argv`/stdin separates the build from the data.

```transcript
$ printf '#include <stdio.h>\nint main(int argc, char **argv) { if (argc > 1) printf("arg=%%s\\n", argv[1]); return argc > 1 ? 0 : 3; }\n' > args.c; gcc -std=c11 -O2 -Wall -Wextra -Werror args.c -o args && ./args hello
arg=hello
$ ./args; echo "status=$?"
status=3
$ ./args hello >/dev/null; echo "status=$?"
status=0
```

`-O2` enables optimizations that can expose undefined behavior; never rely on optimization to hide a bug. `-g` makes debug builds larger but lets debuggers map machine instructions back to source lines; release builds often use `-O2` without `-g`, or `-O2 -g` for usable stack traces. Always pass runtime strings as quoted shell arguments (`./args "$name"`), never by pasting them into generated C source, which invites injection and compile errors.
:::
