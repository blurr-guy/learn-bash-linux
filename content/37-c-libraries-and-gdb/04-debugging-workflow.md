:::why "Compile with debug information, isolate behaviour with traces, and know the essential gdb commands even when it is unavailable"

Debugging is a method, not a single tool. Start by making failures reproducible with the smallest input, then compile with `-g -O0` so the binary keeps source line information and variables are not optimized away; keep `-Wall -Wextra -Werror` enabled so obvious mistakes surface at compile time. Add temporary `fprintf(stderr, "x=%d\n", x);` statements or conditional logging behind `-DDEBUG` to observe values at the point where behaviour diverges from expectations. Print markers at function entry and exit, print sizes and counts, and remove or gate verbose traces before shipping. For memory issues, sanitizers (`-fsanitize=address,undefined`) often point directly at the failing access without any debugger.

When `gdb` is installed, run `gdb ./program`, use `break main` or `break file.c:42` to set breakpoints, and `run` (with arguments after it) to start. Execution stops before the breakpoint line; `next` steps over function calls, `step` steps into them, `print expr` (or `p`) shows values, `list` shows source, `bt` prints the call stack and `continue` resumes until the next breakpoint. A crash stops with a signal; `bt` shows where it happened, `frame N` selects a stack frame and `info locals` lists variables there. `quit` exits, and `set args ...` changes program arguments between runs. Debug builds are slower but map cleanly to source; when a bug disappears under optimization, suspect undefined behavior, missing `volatile`, or timing rather than assuming the optimizer is wrong.

```transcript
$ printf '#include <stdio.h>\nint main(void) { int x = 4;\n#ifdef DEBUG\n    printf("debug x=%%d\\n", x);\n#endif\n    printf("x=%%d\\n", x);\n    return 0;\n}\n' > dbg.c; gcc -std=c11 -Wall -Wextra -Werror -g -O0 dbg.c -o dbg && ./dbg
x=4
$ gcc -std=c11 -Wall -Wextra -Werror -g -O0 -DDEBUG dbg.c -o dbg && ./dbg
debug x=4
x=4
```

Not every environment has `gdb`; this lab intentionally avoids requiring it. The same debugging habits work with printf traces, debug macros, assertions (`assert(condition)` from `<assert.h>`), compiler warnings, sanitizers and careful small tests. If you do use gdb, compile with `-g` and preferably `-O0`; debugging optimized code can show variables as `<optimized out>` and jump lines in surprising orders. Keep debug output on stderr so it never contaminates stdout that scripts or tests compare, and remove noisy traces from final examples and solutions.
:::
