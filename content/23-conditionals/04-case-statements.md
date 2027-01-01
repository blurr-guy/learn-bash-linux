:::why "case matches shell patterns, not regular expressions"

`case WORD in PATTERN) COMMANDS ;; ... esac` compares `WORD` against each pattern in order and runs the first matching branch. Patterns are the same glob patterns as pathname expansion: `*`, `?`, `[abc]`, `[!0-9]`, or alternation with `|`. A branch ends with `;;`; the final branch's `;;` is optional. Quote the expanded word or use the variable directly in the `case` word; wildcards in patterns must stay unquoted.

```transcript
$ for f in app.sh notes.txt photo.PNG; do case $f in *.sh) echo "$f shell";; *.txt) echo "$f text";; *.PNG) echo "$f png";; *) echo "$f other";; esac; done
app.sh shell
notes.txt text
photo.PNG png
$ ext=md; case $ext in md|txt) echo docs;; *) echo unknown;; esac
docs
$ reply=yes; case $reply in y|yes|Y) echo confirmed;; '') echo blank;; *) echo no;; esac
confirmed
```

Pattern matching is case-sensitive; lowercase first (`${word,,}`) when input case should not matter. `case` cannot express numeric ranges like `10..19` directly, but you can combine it with arithmetic checks inside branches. Bash also supports `;&` (fall through to the next branch body) and `;;&` (continue testing later patterns), but ordinary `;;` is portable and clearest. Always have a `*)` default branch, and end with `esac` (case spelled backwards).
:::
