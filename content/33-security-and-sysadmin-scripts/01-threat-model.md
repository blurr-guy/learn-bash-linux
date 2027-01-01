:::why "Scripts parse hostile text and run with your privileges; validate inputs and never evaluate data"

A defensive sysadmin script assumes every input is hostile: command-line arguments, file names, log lines, CSV/JSON fields and environment variables. If a value can reach `eval`, `sh -c`, an unquoted expansion, or the option position of a command, an attacker can turn data into code or flags. The basic defenses are mechanical: quote every expansion (`"$var"`, `"$@"`), put `--` before file-name operands, pass patterns with `-e`/`-F`, use argument arrays for external commands, validate values against strict allow-list regexes, and never `eval` or `source` input. Run scripts with the least privilege they need and make audit scripts read-only by default—print findings, do not silently change permissions or delete files.

```transcript
$ name='-rf'; printf '%s\n' -- "$name"; mkdir -p -- demo; touch -- "demo/$name" "demo/normal"; printf '<%s>\n' demo/*
--
-rf
<demo/-rf>
<demo/normal>
$ pat='.*'; printf 'abc\n' | grep -F -e "$pat" >/dev/null; echo "literal-nomatch=$?"
literal-nomatch=1
$ v='ok; rm -rf /'; if [[ $v =~ ^[A-Za-z0-9._-]+$ ]]; then echo allowed; else echo rejected; fi
rejected
$ cmd=(printf '%s|' 'a b' "'quote'"); "${cmd[@]}"; echo
a b|'quote'|
$ printf 'line one\nline two\n' | tr '\n' ' '; echo
line one line two
```

Notice the difference between data and code: `grep -F -e "$pat"` treats the pattern literally even when it contains regex metacharacters, and an argument array preserves spaces and quotes without re-parsing them. When validating, reject rather than sanitise when possible: a user name matching `^[A-Za-z0-9._-]+$` or a host matching a strict pattern cannot inject shell syntax. For output that will be logged, strip or escape carriage returns and newlines so one hostile input cannot forge extra log lines.
:::
