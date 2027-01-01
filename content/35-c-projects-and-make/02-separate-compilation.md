:::why "Compile each .c file once to an object, then relink only when needed instead of recompiling everything"

Splitting compilation into two steps is the foundation of fast builds. `gcc -c file.c -o file.o` runs preprocessing, compilation and assembly but stops before linking, producing a relocatable object file. A `.o` file contains machine code and a symbol table: functions it defines (such as `T main` or `T add`) and symbols it needs from elsewhere (such as `U printf` or `U add`). The linker then combines object files with the C standard library, resolves undefined symbols, and writes the final executable.

For a project with `main.c` and `add.c`, compile both to `.o` files and link them with `gcc main.o add.o -o app`. The advantage appears when you change one source: only its object needs rebuilding, then the quick link step reruns. With direct `gcc main.c add.c -o app`, every invocation recompiles everything. Keep object files in a dedicated build directory such as `build/` so source directories stay clean and deleting build artifacts is easy. If linking fails with `undefined reference to 'add'`, you either forgot to compile `add.c` into an object or forgot to pass that object to the link command; if it complains about duplicate definitions, you included or linked something twice.

```transcript
$ mkdir -p build; printf 'int add(int a, int b) { return a + b; }\n' > add.c; printf '#include <stdio.h>\nint add(int a, int b);\nint main(void) { printf("sum=%%d\\n", add(3, 4)); return 0; }\n' > main.c; gcc -std=c11 -Wall -Wextra -Werror -c main.c -o build/main.o && gcc -std=c11 -Wall -Wextra -Werror -c add.c -o build/add.o && test -s build/main.o && test -s build/add.o && echo objects-ok
objects-ok
$ gcc build/main.o build/add.o -o build/app && ./build/app
sum=7
```

Compiling with `-c` still type-checks calls against prototypes, so the header in each source file matters. Object files are platform- and compiler-dependent; never commit them to version control. When you later use `ar` to build static libraries, archive `.o` files; when you use shared libraries, compile with `-fPIC` before linking. For now, manual separate compilation shows exactly what a Makefile will automate.
:::
