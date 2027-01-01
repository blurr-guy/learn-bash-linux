:::why "Know which file runs for login, interactive and script shells"

Bash reads different startup files depending on how it starts. This is why an alias works in your terminal but not in a script, and why an exported variable may be missing over SSH.

| Shell type | Reads |
|---|---|
| Login shell (SSH, `bash -l`, console login) | `/etc/profile`, then first of `~/.bash_profile`, `~/.bash_login`, `~/.profile` |
| Interactive non-login (new terminal tab) | `/etc/bash.bashrc` (some distros), then `~/.bashrc` |
| Non-interactive script (`bash script.sh`) | **none** of the above; it inherits exported variables only |

A common pattern is for `~/.bash_profile` to `source ~/.bashrc` so login shells also get aliases and functions. `source FILE` (or `. FILE`) executes a file in the **current** shell; running `bash FILE` executes it in a child.

`alias` defines a textual shortcut that is expanded only when an alias is allowed (interactive shells, or `shopt -s expand_aliases`) and only for the first word of a command; it cannot take real arguments and is not inherited by scripts. A **shell function** is a named block that takes positional arguments, can have local variables and returns an exit status — use functions for anything a script must rely on.

```transcript
$ printf '%s\n' "alias hi='echo hello-alias'" > sample.bashrc
$ bash --noprofile --norc -c 'source sample.bashrc; alias hi'
alias hi='echo hello-alias'
$ bash --noprofile --norc -c 'hi() { echo "hello-function $1"; }; hi lab'
hello-function lab
$ bash --noprofile --norc -c 'source sample.bashrc; alias'
alias hi='echo hello-alias'
```
:::
