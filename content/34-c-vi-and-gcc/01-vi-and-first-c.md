:::why "You need a reliable editor over SSH and a mental model of how C source becomes a running program"

`vi` is the POSIX screen editor available on almost every Unix system, including minimal servers and rescue environments. It has two modes that beginners must keep straight: **insert mode**, where keystrokes become text, and **command mode**, where keystrokes are editing commands. Start `vi file.c`, press `i` to insert, type your code, press `Esc` to return to command mode, then `:wq` to write and quit. `:q!` quits and discards changes. In command mode, `h j k l` move left/down/up/right, `x` deletes a character, `dd` deletes a line, `u` undoes, `/pattern` searches forward, and `:set number` shows line numbers. Nothing is saved until you write.

Once the file is saved, the C compiler driver `gcc` turns it into an executable. A minimal program includes `<stdio.h>` for `printf`/`puts`, defines `int main(void)`, and returns `0` to report success. Compile with strict warnings from day one: `gcc -std=c11 -Wall -Wextra -Werror hello.c -o hello`. The flags select the C11 standard, enable most useful warnings, and make warnings fatal so problems never hide in compiler noise. Run the result as `./hello`; the leading `./` tells the shell to execute the file in the current directory rather than search `PATH`.

```transcript
$ printf '#include <stdio.h>\nint main(void) {\n    printf("Hello, C!\\n");\n    return 0;\n}\n' > hello.c; gcc -std=c11 -Wall -Wextra -Werror hello.c -o hello; ./hello
Hello, C!
$ gcc -std=c11 -Wall -Wextra -Werror hello.c -o hello && echo "build-ok"
build-ok
```

Keep one source file per program until you are comfortable with the edit-compile-run loop. If compilation fails, `gcc` writes diagnostics to stderr with the file, line and column; read the first error before looking at later ones, because one missing semicolon can trigger several follow-on messages. Use a simple temporary directory or the lab's `workspace/` directory for experiments so generated binaries never pollute lab files.
:::
