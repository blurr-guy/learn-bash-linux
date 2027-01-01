:::why "Quote every expansion, use --, validate input and keep untrusted data out of eval"

Quoting is the core safety rule: write `"$var"`, `"$@"`, `"${arr[@]}"` and `"$(cmd)"` everywhere. Use `--` before user-supplied file names so a name like `-rf` is treated as an operand, not an option. Validate arguments before acting: an allow-list regex (`[[ $name =~ ^[A-Za-z0-9._-]+$ ]]`) is safer than a deny-list. Build commands as arrays (`cmd=(grep -F -- "$pat" "$file"); "${cmd[@]}"`) instead of string concatenation, and **never** feed input to `eval`; avoid `source` on data files as well.

```transcript
$ printf 'one\ntwo\n' > file.txt; for f in file.txt; do wc -l < "$f" | tr -d ' '; done
2
$ mkdir -p -- d; touch -- d/-weird d/normal; printf '<%s>\n' d/*
<d/-weird>
<d/normal>
$ cmd=(printf '%s\n' "a b" ""); "${cmd[@]}" | wc -l | tr -d ' '
2
$ v='12x'; if [[ $v =~ ^[0-9]+$ ]]; then echo number; else echo bad; fi
bad
$ printf 'x\n' > 'my file.txt'; cp -p -- 'my file.txt' 'copy file.txt'; cat 'copy file.txt'
x
```

Do not parse `ls`: `for f in $(ls)` splits on spaces and newlines, expands wildcards found in file names and silently drops hidden files. Iterate globs (`for f in ./*.txt` with `nullglob` when needed), arrays, or `find ... -print0` with `IFS= read -r -d ''`. Check a command exists with `command -v tool >/dev/null || die ...` before depending on it. Prefer `[[ ]]` for pattern and string tests, validate integers with a regex and base-10 conversion (`$((10#$n))`) before arithmetic, and reject or canonicalise anything you will pass to another interpreter.
:::
