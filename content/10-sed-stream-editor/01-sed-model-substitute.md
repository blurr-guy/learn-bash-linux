:::why "sed edits a stream line by line without opening an editor"

`sed` (stream editor) reads input one line at a time into the **pattern space**, applies your commands, prints the pattern space, and moves on. You never edit the file in place unless you ask; by default sed is a filter. Its most-used command is substitution:

```text
s/REGEX/REPLACEMENT/FLAGS
```

`sed 's/cat/dog/' file` replaces the **first** match on each line. Add `g` to replace every match on the line. Any character can be the delimiter; choose one that is not in your data, such as `s|/usr/local|/opt|`.

```transcript
$ printf 'teh cat and teh dog\nteh bird\n' > notes.txt
$ sed 's/teh/the/' notes.txt
the cat and teh dog
the bird
$ sed 's/teh/the/g' notes.txt
the cat and the dog
the bird
$ printf '/usr/local/bin\n' | sed 's|/usr/local|/opt|'
/opt/bin
```
:::
