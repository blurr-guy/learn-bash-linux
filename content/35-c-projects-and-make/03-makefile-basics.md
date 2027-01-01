:::why "Automate the edit-compile-run loop with make's three-part rule syntax and tab-indented recipes"

`make` reads a file named `Makefile` (or `makefile`) and compares timestamps to run only what is out of date. A rule has three parts: a **target** (the file to build or action to run), **prerequisites** (files it depends on), and a **recipe** (shell commands that build the target). The recipe lines must begin with a **tab**, not spaces; spaces produce the classic "missing separator" error. A simple rule looks like:

```make
hello: hello.c
	$(CC) $(CFLAGS) hello.c -o hello
```

`make` with no arguments builds the first target that does not start with a dot. If `hello` exists and is newer than `hello.c`, make says it is up to date and does nothing; if `hello.c` changes or `hello` is missing, the recipe runs. Variables such as `CC` and `CFLAGS` expand with `$(NAME)` and can be overridden on the command line (`make CFLAGS='-O2'`). Use `?=` to assign a default only when the variable is not already set. Special targets can be marked with `.PHONY` when they do not correspond to real files: `clean` should always run `rm -f hello`, even if a file named `clean` happens to exist.

```transcript
$ printf 'CC ?= gcc\nCFLAGS ?= -std=c11 -Wall -Wextra -Werror\nhello: hello.c\n\t$(CC) $(CFLAGS) hello.c -o hello\nclean:\n\trm -f hello\n.PHONY: clean\n' > Makefile; printf '#include <stdio.h>\nint main(void) { puts("hello from make"); return 0; }\n' > hello.c; make -s && ./hello
hello from make
$ make -s clean && test ! -e hello && echo clean-ok
clean-ok
$ make -s && test -x hello && echo rebuilt
rebuilt
```

`make -s` suppresses echoing recipe commands, which is useful in transcripts and scripts; without `-s`, make prints each command before running it. `make -n` prints commands without executing them, a safe way to inspect what would happen. Recipes run in separate shells, one per logical line, with the target's directory as the working directory, so `cd` on one line does not persist to the next. Use `make -C DIR` to change into a project directory before reading its Makefile; scripts should pass `-s` and check make's exit status just as with any other command.
:::
