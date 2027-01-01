:::why "Write concise Makefiles that scale with variables, pattern rules and $@, $< and $^"

Hard-coding compiler commands in every rule duplicates knowledge and invites drift. Define variables at the top of the Makefile: `CC ?= gcc` lets callers override the compiler, `CFLAGS ?= -std=c11 -Wall -Wextra -Werror` centralizes warning flags, and `TARGET := app` names the output. `:=` expands the right-hand side immediately (simple expansion), while `=` expands recursively each time the variable is used; either works for constants, but `:=` avoids surprises when variables depend on each other. Command-line overrides (`make CFLAGS='...'`) take precedence over assignments inside the Makefile, including `:=`, unless you use `override`.

**Pattern rules** describe how to build a class of files: `%.o: %.c` means any `foo.o` can be built from `foo.c` using the recipe with automatic variables. Inside a recipe, `$@` is the target name, `$<` is the first prerequisite, `$^` is the list of all prerequisites, and `$*` is the pattern stem. A typical two-stage build compiles each `.c` to `.o` with `-c -o $@ $<`, then links all objects into the executable with `$(CC) $(CFLAGS) -o $@ $^`. Header dependencies belong on the object rules—either explicitly (add `util.h` as a prerequisite of the pattern rule) or later with generated `.d` files.

```transcript
$ printf 'int twice(int n);\n' > util.h; printf '#include "util.h"\nint twice(int n) { return n + n; }\n' > util.c; printf '#include <stdio.h>\n#include "util.h"\nint main(void) { printf("twice=%%d\\n", twice(9)); return 0; }\n' > main.c; printf 'CC ?= gcc\nCFLAGS ?= -std=c11 -Wall -Wextra -Werror\nTARGET := app\nOBJS := main.o util.o\nall: $(TARGET)\n$(TARGET): $(OBJS)\n\t$(CC) $(CFLAGS) -o $@ $^\n%%.o: %%.c util.h\n\t$(CC) $(CFLAGS) -c -o $@ $<\nclean:\n\trm -f $(TARGET) $(OBJS)\n.PHONY: all clean\n' > Makefile; make -s && ./app
twice=18
$ make -s clean && test ! -e app && test ! -e main.o && test ! -e util.o && echo clean-ok
clean-ok
$ make -s CFLAGS='-std=c11 -Wall -Wextra -Werror -O2' && ./app
twice=18
```

Note that `%` inside a `printf` format string for a Makefile must be doubled as `%%` so printf outputs a single `%`; in a here-document written directly to disk you write `%.o` unchanged. When you override `CFLAGS` on the command line, include the strict warning flags again or you temporarily lose them. Keep `all` as the first target and list it in `.PHONY`; if the real target is `app`, `all` should depend on `$(TARGET)` rather than duplicating its recipe.
:::
