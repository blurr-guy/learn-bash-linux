:::why "Commands should not need a file name to read input"
Half of UNIX is built around commands that read a stream and write a stream. `sort`, `wc`, `cat`,
`grep` and thousands more work the same whether the bytes come from a keyboard, a pipe or a script
literal. Input redirection lets you connect a file to that stream. Here-documents and here-strings
let you embed several lines or one line of input directly in a command, without creating a file at
all. Once you can feed a command from all three sources, your scripts stop depending on temporary
files and fragile `echo |` tricks.
:::

## `<` connects a file to standard input

The input redirection operator `<` opens a file for reading and attaches it to fd 0:

```transcript
$ printf 'banana\napple\ncherry\n' > fruits.txt
$ sort < fruits.txt
apple
banana
cherry
$ wc -l < fruits.txt
3
$ wc -l fruits.txt
3 fruits.txt
```

The second and third commands read the same bytes, but `wc` behaves differently. Given a file name
as an argument, `wc` opens the file itself and reports the name. Given a redirected stdin, it only
knows it is reading a stream, so it prints only the count. Scripts usually prefer
`wc -l < file` because the output is a clean number that can be stored in a variable:

```bash
lines=$(wc -l < report.txt)
printf 'report.txt has %s lines\n' "$lines"
```

`<` is optional when a command already accepts a file name. `sort fruits.txt` and
`sort < fruits.txt` produce the same sorted output. The redirection form matters when a command
takes no file argument (`read`, many filters in a pipeline) or when you want to be explicit about
the stream.

## Here-documents: several lines inside a command

A **here-document** feeds every line between a marker and the same marker again to a command's
standard input. The syntax is `<<DELIMITER`: the shell reads the following lines until a line
containing only `DELIMITER`, then runs the command with those lines as stdin.

```bash
cat <<'END'
$HOME is not expanded here
because the delimiter is quoted
END
```

Output:

```text
$HOME is not expanded here
because the delimiter is quoted
```

It is most often used to write a multi-line file in one step:

```bash
cat > profile.txt <<'END'
name=student
shell=bash
END
```

The shell connects the here-document to `cat`'s stdin and redirects `cat`'s stdout to `profile.txt`,
so the file receives exactly those lines. You can prove it afterwards with `cat profile.txt`. Such
scripts are not executed by the lesson transcript checker (a transcript command is one line by
definition), so the heredoc examples here are shown as ordinary Bash blocks with their expected
output nearby.

### Quoted versus unquoted delimiter

The delimiter word decides whether the shell expands things inside the body:

| Form | Expands `$name`, `$(cmd)`, backticks? | Use for |
|---|---|---|
| `<<EOF` | **yes** — behaves like double quotes | templates where variables should be filled in |
| `<<'EOF'` | **no** — everything is literal | scripts, config files, text containing `$` or backticks |
| `<<\EOF` | **no** — the backslash quotes the delimiter | same as single quotes |

Unquoted delimiter with a variable:

```bash
name=student
cat <<EOF
Hello, $name
Your home is $HOME
EOF
```

```text
Hello, student
Your home is /home/student
```

Quoted delimiter with the same text:

```bash
cat <<'EOF'
Hello, $name
Your home is $HOME
EOF
```

```text
Hello, $name
Your home is $HOME
```

Quoting the delimiter also switches off command substitution and arithmetic expansion, so
`` `date` `` and `$(date)` stay as typed. That is exactly what you want when the here-document is a
piece of code or a configuration file that will be processed later.

:::warning "Quote the delimiter when writing code or config"
If you write a script or config file with an unquoted `<<EOF`, any `$variable` or `$(command)` in
the content is expanded **now**, when the file is created. A literal `$PATH` in a cron file becomes
your current path; a backtick in documentation runs a command. Use `<<'EOF'` for anything meant to
be read literally, and reserve unquoted `<<EOF` for templates you deliberately want expanded.
:::

### Indenting with `<<-`

Plain `<<` requires the closing delimiter to be at the very start of a line, which is awkward
inside indented code. `<<-` (the minus sign) strips leading **tab** characters from every body line
and from the closing delimiter. It does not strip spaces.

```text
if true; then
	cat <<-EOF
	indented with tabs
	EOF
fi
```

Spaces inside the body are preserved; only leading tabs are removed. Editors that convert tabs to
spaces will break this form, so `<<-` is best avoided in shared code unless the project has a clear
tab policy.

### Delimiter rules that catch people

- The closing delimiter must appear on a line by itself, with no trailing spaces and (for `<<-`)
  only leading tabs.
- `EOF` inside the body is fine; a line that is exactly `EOF` ends the document.
- `<< EOF` with a space after `<<` also works in Bash, but `<<EOF` is the conventional spelling.
- If the closing delimiter never appears, Bash reports
  `warning: here-document at line N delimited by end-of-file (wanted 'EOF')` on stderr and uses
  the rest of the input as the body. Inside a script, that usually means a later command was
  swallowed as text.
- A here-document ends where the delimiter line ends; a command on the same line after the
  delimiter is not how the syntax works. Put redirections such as `> file` on the `cat` line:
  `cat > file <<'EOF'`.

## Here-strings: one line without a pipe

Bash and several other modern shells add a shorthand for a one-line here-document:

```text
<<< word
```

`word` is expanded exactly as a normal argument (quotes, variables, command substitution) and
then fed to standard input followed by a newline. It is faster and cleaner than
`echo "$word" | command` and avoids the classic problem that `echo` interprets options such as
`-n` or `-e`.

```transcript
$ read -r first rest <<< 'one two three'
$ printf '%s | %s\n' "$first" "$rest"
one | two three
$ wc -w <<< 'one two three'
3
```

`read` receives `one two three\n`, puts `one` in `first` and the remainder in `rest`. `wc -w`
counts the three words. A variable works the same way:

```transcript
$ greeting='hello bash'
$ cat <<< "$greeting"
hello bash
```

Here-strings are not POSIX `sh` syntax. Bash, ksh and zsh support `<<<`; if a script must run under
`/bin/sh` on every system, use a here-document or `printf … |` instead. This lab targets Bash, so
you can use them freely.

## Feeding a loop line by line

The standard pattern for reading a stream in Bash is `while IFS= read -r line`:

```transcript
$ printf 'alpha\nbeta\ngamma\n' | while IFS= read -r line; do printf 'item: %s\n' "$line"; done
item: alpha
item: beta
item: gamma
```

Three details make this idiom work:

- `IFS=` clears the internal field separator so leading and trailing whitespace on each line is
  preserved. Without it, `read` trims spaces and splits.
- `-r` stops backslash from being treated as an escape character.
- `read` returns non-zero at end-of-file. The loop stops, but the last line is still processed
  before that happens. If the input's final line has no newline, `read` still puts it in the
  variable but returns non-zero, so some scripts use `while IFS= read -r line || [ -n "$line" ]`.

With a here-string you can feed a literal list:

```transcript
$ while IFS= read -r name; do printf 'hello, %s\n' "$name"; done <<< $'Ada\nGrace\nLinus'
hello, Ada
hello, Grace
hello, Linus
```

The `$'…'` ANSI-C quoting is Bash's way to write real newlines and tabs in one argument. It is
handy for tiny tests, though real data normally arrives through a file or pipe.

:::tip "Pick the cleanest input source"
- A file already exists? Use `< file`.
- Several literal lines are part of the script? Use `<<'EOF'` when they must stay literal, or
  `<<EOF` when variables must expand.
- One short string is computed in the script? Use `<<< "$value"`.
- Another command produces the data? Use a pipe `command |`.
:::

:::mistake "`read` ate my backslashes and spaces"
Without `IFS=` and `-r`, `read line` strips leading and trailing whitespace, splits on any space,
and interprets backslashes. A Windows path or a line with indentation arrives damaged. Use
`IFS= read -r line` in loops, and a separate dummy variable (`read -r first rest`) when you want to
split only the first word.
:::

:::mistake "The here-document swallowed the next command"
If the closing `EOF` line is missing, misspelled, or has trailing spaces, the shell keeps reading
lines as here-document text until EOF. The symptom is often a command that "never ran" or a strange
`warning: here-document at line N delimited by end-of-file (wanted 'EOF')`. Check that the
delimiter is alone on its line, with no spaces after it.
:::

:::exam "Exam tip — input redirection and here-documents"
Questions ask *"What is input redirection?"*, *"Differentiate `sort < file` from `sort file`"* and
*"How do you give multi-line input to a command in a shell script?"*. Mention fd 0, the `<`
operator, the `<<DELIMITER` form, and the quoted-delimiter rule. A clear comparison of `<<EOF`
(expands) versus `<<'EOF'` (literal) earns marks, as does noting that `<<<` is a Bash here-string
and that `while IFS= read -r line` is the safe loop.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. What fd does `< file` redirect, and which command sees the file's data?
2. Why does `wc -l < file` print less text than `wc -l file`?
3. What is the difference between `<<EOF` and `<<'EOF'`?
4. What does the `-` in `<<-EOF` strip, and what does it not strip?
5. What does `IFS= read -r line` preserve that plain `read line` does not?
:::
