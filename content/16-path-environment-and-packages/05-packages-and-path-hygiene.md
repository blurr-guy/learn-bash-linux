:::why "Software arrives through a package manager and lives in PATH"

A **package manager** installs, upgrades, queries and removes software and tracks which package owns which files. Families differ in tool names, but the tasks are the same:

| Task | Debian/Ubuntu (`.deb`) | Fedora/RHEL (`.rpm`) | Arch | Alpine | macOS (Homebrew) |
|---|---|---|---|---|---|
| refresh metadata / install / remove | `apt update`, `apt install P`, `apt remove P` | `dnf install P`, `dnf remove P` | `pacman -Sy P`, `pacman -R P` | `apk add P`, `apk del P` | `brew install P`, `brew uninstall P` |
| list installed | `dpkg -l` | `rpm -qa` | `pacman -Q` | `apk info` | `brew list` |
| query one package | `dpkg -s P`, `apt-cache policy P` | `rpm -q P` | `pacman -Q P` | `apk info -a P` | `brew info P` |
| which package owns a file | `dpkg -S /path` | `rpm -qf /path` | `pacman -Qo /path` | `apk info --who-owns /path` | `brew which-formula` |
| list package files | `dpkg -L P` | `rpm -ql P` | `pacman -Ql P` | `apk info -L P` | — |

Installing a package writes executables into a directory already on `PATH` (commonly `/usr/bin` or `/usr/local/bin`) and libraries under `/usr/lib`. After installing or removing a tool in a directory you just added, run `hash -r` if your shell remembers the old location. Avoid editing system `PATH` per-use: put personal binaries in `~/.local/bin` or `~/bin` and add that directory **once** in your shell startup file, at the **end** if system copies should win or at the **front** if your copy should shadow the system one.

```transcript
$ printf 'ii  curl  8.5.0-1  amd64  command line tool\nrc  oldtool  1.0  amd64  removed config\nii  jq  1.7.1-1  amd64  JSON processor\n' > pkg.txt
$ awk '$1 == "ii" { printf "%s=%s\n", $2, $3 }' pkg.txt
curl=8.5.0-1
jq=1.7.1-1
$ printf 'a/b:/usr/bin:/bin:/usr/bin\n' | awk -F: '{ for (i = 1; i <= NF; i++) if ($i != "") print i ":" $i }'
1:a/b
2:/usr/bin
3:/bin
4:/usr/bin
$ printf '/usr/local/bin:/usr/bin:/bin:/usr/bin\n' | tr ':' '\n' | LC_ALL=C sort | uniq -d
/usr/bin
```

Never install packages or edit system files in a lab checker; scripts in this module only parse sample package listings and PATH strings. On real machines prefer your distribution's packages to random downloads, check `command -v tool` after installing, and keep `PATH` free of duplicates and empty entries.
:::
