:::why "List every prerequisite that affects an object so make rebuilds correctly and clean removes only generated files"

Make decides whether to rebuild a target by comparing modification times: if any prerequisite is newer than the target, the recipe runs. That makes dependency lists correctness-critical. An object file depends not only on its `.c` file but on every header it includes—directly or indirectly. If you forget `util.h` in `main.o: main.c util.h` (or in the pattern rule prerequisite list), editing a macro in the header leaves a stale `main.o` and your program keeps printing old values. For small projects, explicit header prerequisites are fine; for larger ones, compiler-generated dependency files (`-MMD -MP`) capture nested includes automatically.

`clean` should remove generated files—the executable, object files and dependency files—without touching sources or user data. Declare it `.PHONY` so make always runs its recipe even if a file named `clean` exists. Never write `rm -rf .` or an unguarded variable like `rm -rf $(BUILD_DIR)`; use explicit paths or variables that are always defined and non-empty, and quote expansions. Rebuilding from clean (`make clean && make`) verifies that the Makefile does not depend on leftover artifacts. Do not commit build outputs; version control should hold sources, headers and the Makefile.

```transcript
$ printf '#ifndef LIB_H\n#define LIB_H\n#define VALUE 5\n#endif\n' > lib.h; printf '#include "lib.h"\nint get(void) { return VALUE; }\n' > lib.c; printf '#include <stdio.h>\nint get(void);\nint main(void) { printf("value=%%d\\n", get()); return 0; }\n' > main.c; printf 'CC ?= gcc\nCFLAGS ?= -std=c11 -Wall -Wextra -Werror\napp: main.o lib.o\n\t$(CC) $(CFLAGS) -o $@ $^\n%%.o: %%.c lib.h\n\t$(CC) $(CFLAGS) -c -o $@ $<\nclean:\n\trm -f app main.o lib.o\n.PHONY: clean\n' > Makefile; make -s && ./app
value=5
$ printf '#ifndef LIB_H\n#define LIB_H\n#define VALUE 9\n#endif\n' > lib.h; sleep 1; touch lib.h; make -s && ./app
value=9
$ make -s clean && test ! -e app && test ! -e main.o && test ! -e lib.o && echo clean-ok
clean-ok
```

Waiting one second and touching the header guarantees its timestamp is newer than the objects, so the rebuild is deterministic even on filesystems with coarse timestamp resolution. In normal use, editing the header changes its timestamp automatically. If a build behaves as if changes were ignored, check that the header is listed as a prerequisite (or that generated `.d` files are included) and that the target you ran actually depends on the stale object.
:::
