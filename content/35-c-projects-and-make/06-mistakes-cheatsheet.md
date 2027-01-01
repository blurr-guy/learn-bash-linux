:::why "Spaces instead of tabs, missing header prerequisites and unsafe clean recipes break Makefiles"

Review these mistakes before writing project build scripts.

## Common mistakes

:::mistake "Spaces instead of a tab before recipes"
Every recipe line must start with a tab character. Copying a Makefile through an editor that converts tabs to spaces produces `missing separator` errors. Use `cat -A Makefile` or your editor's whitespace display to diagnose it.
:::

:::mistake "Missing header dependencies"
If `main.o` does not list the headers it includes, editing a macro in a header will not trigger a rebuild and the executable silently uses old code. Add headers as prerequisites or use `-MMD -MP` dependency files.
:::

:::mistake "Forgetting .PHONY for clean and all"
If a file named `clean` exists, make treats the target as up to date and skips the recipe. Mark non-file targets `.PHONY` so they always run.
:::

:::mistake "Destructive or unguarded clean"
A clean rule must only remove known build artifacts. Avoid `rm -rf` on unset variables or broad paths, and keep sources and user files safe.
:::

## Cheat sheet

| Task | Makefile / command |
|---|---|
| Default compiler and flags | `CC ?= gcc` / `CFLAGS ?= -std=c11 -Wall -Wextra -Werror` |
| Rule shape | `target: prerequisites` then tab-indented recipe |
| Compile without linking | `$(CC) $(CFLAGS) -c -o $@ $<` |
| Link objects | `$(CC) $(CFLAGS) -o $@ $^` |
| Pattern rule | `%.o: %.c` |
| Automatic variables | `$@` target, `$<` first prerequisite, `$^` all prerequisites |
| Generated header deps | add `-MMD -MP` when compiling, then `-include $(DEPS)` |
| Phony targets | `.PHONY: all clean` |
| Run in another directory | `make -s -C DIR` |
| Dry run | `make -n` |
| Conservative clean | `clean:` with tab then `rm -f app main.o` |

## Checkpoint answers

1. Make builds the first target in the Makefile that does not start with a dot; conventionally that is `all`.
2. Recipe lines must start with a tab. `make` reports `missing separator` when spaces are used.
3. A prerequisite newer than the target triggers the recipe; make uses timestamps, not content hashes.
4. `$@` is the target, `$<` is the first prerequisite and `$^` is all prerequisites.
5. `.PHONY` marks targets that do not represent actual files so their recipes always run.
6. List every included header as a prerequisite of the object, or generate dependency files with `-MMD -MP` and include them.
7. `CC ?= gcc` sets a default that a command-line override like `make CC=clang` can replace.
8. Missing header dependencies leave stale objects and old output; adding the header prerequisite makes make rebuild and pick up the new macro value.

:::
