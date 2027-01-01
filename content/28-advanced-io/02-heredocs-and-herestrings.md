:::why "Feed multi-line text with <<EOF or one line with <<<"

A **here-document** supplies stdin from following lines until a delimiter: `command <<EOF ... EOF`. Without quotes around the delimiter, parameters, command substitution and arithmetic expand; with `<<'EOF'` or `<<"EOF"` the body is literal. `<<-EOF` strips leading **tabs** (not spaces) from body lines and the delimiter. A **here-string** `command <<< "$word"` appends one newline and feeds the word as stdin without forking a pipeline in Bash.

```transcript
$ bash -c $'name=Ada\ncat <<EOF\nHello, $name\nEOF'
Hello, Ada
$ bash -c $'cat <<\'EOF\'\nliteral $HOME\nEOF'
literal $HOME
$ cat <<< "hello read"
hello read
$ bash -c $'cat <<-EOF\n\ttabbed line\n\tEOF'
tabbed line
```

Fixed expansions into a here-doc are safe, but if a variable contains `$(...)`? It is not re-evaluated: expansion happens once while building the here-document, so contents of variables are not executed. Prefer quoted `<<'EOF'` for scripts, SQL, config files and generated code so `$` signs stay literal; use unquoted `<<EOF` only when you deliberately want expansion. Here-docs are ideal for writing multiple lines without `echo -e` or fragile quoting.
:::
