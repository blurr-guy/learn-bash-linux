:::why "Every unquoted character is an instruction to the shell"
The shell parses a command line before running it. Characters like `$`, `*`, `?`, ` `, `;`, `&`, `|`, `<`, `>` and backslash have syntax meaning when unquoted. Quoting tells the shell to treat text literally, and the **type** of quote decides how literally. Get this wrong and filenames split apart, variables stay unexpanded, or an innocent `echo hello; rm ...` runs two commands. Three mechanisms cover everything: single quotes, double quotes and backslash escaping.
:::

## The three quoting styles

| Style | Expands `$var`, `$(cmd)`, `$((...))`? | Stops globbing and word splitting? | Can contain the quote itself? |
|---|---|---|---|
| Single quotes `'...'` | no — everything is literal | yes | not directly (use `'\''`) |
| Double quotes `"..."` | yes | yes | yes, escaped or in concatenation |
| Backslash `\x` | only for the single next character | escapes that character | yes |

```transcript
$ name=world
$ printf '%s\n' "hello $name" 'hello $name'
hello world
hello $name
$ printf '%s\n' "sum=$((2 + 3))" 'sum=$((2 + 3))'
sum=5
sum=$((2 + 3))
$ printf '%s\n' hello\ world "two words" 'three words'
hello world
two words
three words
```

- **Single quotes are completely literal.** You cannot put a single quote inside single quotes; close, escape, reopen: `'it'\''s'`. A newline inside single quotes is allowed and becomes part of the same word.
- **Double quotes still expand** parameters, command substitution and arithmetic, and process backslash before `$`, `` ` ``, `"`, `\` and newline. They **disable** word splitting and pathname expansion. `"$var"` keeps spaces intact.
- **Backslash escapes one character** outside quotes: `hello\ world`, `\$HOME`, `\*`. Inside double quotes it only escapes a small set (`$`, `` ` ``, `"`, `\`, newline); inside single quotes it is just a literal backslash.
- **Concatenation:** adjacent quoted and unquoted pieces join into one word: `"$dir"/"$file"`, `pre"$x"post`.

## Why quote variables

```transcript
$ mkdir -p "my folder" && touch "my folder/report 1.txt"
$ f="my folder/report 1.txt"
$ printf '%s\n' "$f"
my folder/report 1.txt
$ printf '[%s]\n' $f
[my]
[folder/report]
[1.txt]
```

With double quotes the value stays one argument. Unquoted, the shell splits it on spaces into three arguments, and any `*` or `?` inside would then be treated as a glob. Always quote variable expansions in commands: `"$file"`, `"$@"`.

:::exam "Exam tip — which quote stops what"
`"$var"` expands the variable but prevents splitting and globbing. `'$var'` prevents even expansion. `\$var` makes the dollar literal in an unquoted context. If a question asks "how do you print a literal `$HOME`?", the answer is `echo '$HOME'` or `echo "\$HOME"`.
:::
