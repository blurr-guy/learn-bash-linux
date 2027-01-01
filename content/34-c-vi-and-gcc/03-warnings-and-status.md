:::why "Compile cleanly with strict warnings and use the program's return value as a real status channel"

C gives you plenty of rope: implicit conversions, unused variables, wrong `printf` formats and missing returns often compile without complaint at default settings. Tighten the compiler's net with `-std=c11 -Wall -Wextra -Werror`. `-Wall` enables common warnings, `-Wextra` adds extra ones such as sign-comparison and unused parameters, and `-Werror` promotes every warning to an error so the build fails instead of producing a questionable binary. During exploration, `-fsyntax-only` type-checks and warns without emitting a binary—handy for CI gates and for checking a file quickly.

The return value from `main` becomes the process exit status observed by the shell, `$?`. By POSIX convention, `0` means success and `1`–`125` are application-defined failures; the shell truncates the status to the low 8 bits, so return values 0–255 are portable. A program that returns `7` makes `./prog` exit with status 7, and `set -e` or `if ./prog; then ...` reacts to it. Print errors to `stderr` (`fprintf(stderr, ...)`) so pipelines and command substitution do not confuse diagnostics with data on stdout.

```transcript
$ printf '#include <stdio.h>\nint main(void) { int unused = 1; puts("ok"); return 0; }\n' > warn.c; gcc -std=c11 -Wall -Wextra -Werror -o warn warn.c 2>/dev/null; echo "status=$?"
status=1
$ printf 'int main(void) { return 0; }\n' > clean.c; gcc -std=c11 -Wall -Wextra -Werror -fsyntax-only clean.c; echo "status=$?"
status=0
$ printf '#include <stdio.h>\nint main(void) { puts("done"); return 7; }\n' > status.c; gcc -std=c11 -Wall -Wextra -Werror status.c -o status && ./status; echo "status=$?"
done
status=7
```

Do not "fix" warnings by deleting `-Wall` or adding casts blindly. Read the diagnostic: an unused variable often signals a typo in a name, and a `printf` format mismatch can crash on 64-bit systems. Compile with optimization too, such as `-O2`, because some uninitialized-variable warnings appear only when the optimizer analyzes data flow. Keep release and test builds using the same strict flags so warnings are caught before code ships.
:::
