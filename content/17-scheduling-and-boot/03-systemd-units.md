:::why "Every service on a modern Linux box is a text file"
systemd manages services by reading small declarative files called **units**. When a web server
will not start, or a script must run at every boot, the answer is usually a `.service` file and one
or two `systemctl` commands. Reading a unit file is a plain-text skill you already have; this
section shows where units live, what their sections mean, and what each `systemctl` verb actually
changes.
:::

## Units: the nouns of systemd

systemd starts and supervises everything as a **unit** — a named, typed object described by a
configuration file. The unit's type is its file-name suffix:

| Suffix | Unit type | Represents | Example file |
|---|---|---|---|
| `.service` | service | A daemon or one-shot program (sshd, cron, your backup) | `backup.service` |
| `.socket` | socket | A listening socket that starts a service on first connection | `sshd.socket` |
| `.target` | target | A group of units, used like a runlevel | `multi-user.target` |
| `.timer` | timer | A schedule that activates another unit | `backup.timer` |
| `.mount` | mount | A filesystem mount point managed by systemd | `home.mount` |
| `.automount` | automount | Mount on demand | `proc-sys-fs-binfmt_misc.automount` |
| `.path` | path | Activate a service when a file or directory appears | `cups.path` |
| `.device` | device | A device known to udev | `dev-sda1.device` |
| `.swap` | swap | A swap device | `dev-sda2.swap` |

You can see the type of a set of names by stripping the suffix:

```transcript
$ printf 'ssh.service\ncron.service\nbackup.timer\nhome.mount\n' > units.txt
$ sed 's/.*\.//' units.txt | sort | uniq -c | awk '{ print $2, $1 }'
mount 1
service 2
timer 1
```

### Where unit files live

systemd reads three main directories, in order of **increasing precedence**:

| Directory | Purpose | Who edits it |
|---|---|---|
| `/usr/lib/systemd/system/` (or `/lib/systemd/system/` on older systems) | Units installed by packages | Never — your package manager owns it |
| `/run/systemd/system/` | Units created at runtime | Temporary, gone after reboot |
| `/etc/systemd/system/` | Local administrator units and overrides | You |

A file with the same name in `/etc/systemd/system/` shadows the packaged one, and for tweaking an
existing unit the recommended way is a drop-in directory, `/etc/systemd/system/ssh.service.d/` with
a small `.conf` file, or `systemctl edit NAME`. Local units should sit in `/etc/systemd/system/`.

## Anatomy of a unit file

A unit file is an INI-style file: **sections** in square brackets, **directives** as `Key=Value`,
blank lines ignored, `#` or `;` start a comment. A typical `.service` has three sections:

```ini
[Unit]
Description=Nightly backup
Documentation=man:tar(1)
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/backup.sh
User=backup

[Install]
WantedBy=multi-user.target
```

The same file as a verified read:

```transcript
$ printf '[Unit]\nDescription=Nightly backup\nAfter=network.target\n\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/backup.sh\n\n[Install]\nWantedBy=multi-user.target\n' > backup.service
$ grep -n '^\[' backup.service
1:[Unit]
5:[Service]
9:[Install]
```

| Section | Directives you must know | What they do |
|---|---|---|
| `[Unit]` | `Description=`, `After=`, `Before=`, `Wants=`, `Requires=`, `Conflicts=` | Metadata and **ordering** (`After`/`Before`) or **dependency** (`Wants`/`Requires`) relationships. `After` does not start the other unit; combine it with `Wants=` or `Requires=` to both start and order. |
| `[Service]` | `Type=`, `ExecStart=`, `ExecStop=`, `ExecReload=`, `Restart=`, `User=`, `Group=`, `Environment=`, `WorkingDirectory=` | How to launch and supervise the process. `Type=simple` (default) expects `ExecStart` to stay in the foreground; `Type=oneshot` expects it to exit and is ideal for scripts; `Type=forking` is for old daemons that background themselves. `Restart=on-failure` or `always` restarts the process. |
| `[Install]` | `WantedBy=`, `RequiredBy=`, `Alias=` | Used only by `systemctl enable`/`disable`: it says which target should pull this unit in, i.e. when it should start automatically at boot. |

The two directives people look up most often are the command and the install target:

```transcript
$ printf '[Unit]\nDescription=Nightly backup\nAfter=network.target\n\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/backup.sh\n\n[Install]\nWantedBy=multi-user.target\n' > backup.service
$ awk -F= '/^ExecStart=/{print $2}' backup.service
/usr/local/bin/backup.sh
$ awk -F= '/^WantedBy=/{print $2}' backup.service
multi-user.target
```

:::note "Ordering is not a dependency"
`After=network-online.target` only says *if both are started, start the network first*. If nothing
pulls in the network target, the order alone does nothing. That is why the idiom is
`Wants=network-online.target` together with `After=network-online.target`. For a plain local
backup you may not need the network at all.
:::

## systemctl — the control panel

`systemctl` talks to systemd (PID 1) over D-Bus and acts on units. The common verbs fall into two
groups that are easy to confuse:

| Verb | What it does **now** | Survives reboot? |
|---|---|---|
| `start NAME` | Starts the unit immediately | No |
| `stop NAME` | Stops it immediately | No |
| `restart NAME` | Stops then starts it | No |
| `reload NAME` | Asks it to re-read its configuration (if supported) | No |
| `enable NAME` | Creates the symlinks in the target's `.wants/` directory | **Yes** |
| `disable NAME` | Removes those symlinks | **Yes** |
| `status NAME` | Shows active state, recent log lines, main PID, exit code | nothing |
| `is-active NAME` | Prints `active`, `inactive`, `failed`, … | nothing |
| `is-enabled NAME` | Prints `enabled`, `disabled`, `static`, … | nothing |
| `list-units` | Shows units loaded in memory (default: active ones) | nothing |
| `list-unit-files` | Shows installed unit files and whether they are enabled | nothing |
| `daemon-reload` | Makes systemd re-read unit files from disk | nothing |
| `cat NAME` | Shows the unit file and any drop-ins | nothing |

The two-command boot setup is therefore **`enable` then `start`**, and the modern shorthand is
`systemctl enable --now NAME`. Enabling a unit does not start it, and starting a unit does not
enable it. After you create or edit a unit file you must run `systemctl daemon-reload` before
starting the new version; otherwise systemd keeps using what it read earlier.

```transcript
$ printf 'backup.service\nbackup.timer\n' | sed 's/\.service$/.timer/' | sort -u
backup.timer
$ printf 'backup.service\nbackup.timer\n' | cut -d. -f1 | sort -u
backup
```

The first line shows why editing `backup.service` is not enough for a timer setup: a **timer** unit
and a **service** unit are two files with the same stem, and enabling the timer does not copy the
service anywhere.

Typical sessions on a real system look like this (display-only — these commands change or inspect
the live machine, so do not run them in the lab):

```text
# inspect a packaged unit without editing it
systemctl cat ssh

# is it running now? is it enabled for boot?
systemctl status ssh
systemctl is-active ssh
systemctl is-enabled ssh

# what is active right now, and which units exist?
systemctl list-units --type=service
systemctl list-unit-files --type=service

# after editing /etc/systemd/system/backup.service:
systemctl daemon-reload
systemctl enable --now backup.service
systemctl status backup.service
```

:::mistake "Forgetting daemon-reload after editing a unit"
You edit `/etc/systemd/system/backup.service`, run `systemctl restart backup.service`, and the old
command still runs. systemd caches unit files; `restart` alone reloads the process, not the file.
Run `systemctl daemon-reload` first. The warning in `systemctl status` says
`Unit file changed on disk, run 'daemon-reload'`.
:::

:::mistake "Unit not found, or status shows inactive (dead)"
`systemctl start backup` fails with `Unit backup.service could not be found.` Check the full name
with its suffix (`backup.service`, not `backup`), check that the file is in one of the unit
directories with the right extension, and run `systemctl daemon-reload`. If `status` says
`Active: inactive (dead)` the unit exists but is not running — look at the `Process: … status=`
line and `journalctl -u backup.service` for the exit code.
:::

:::warning "Syntax errors fail quietly at boot"
A typo such as `[Services]` or `ExecStart = /usr/local/bin/backup.sh` (spaces around `=`) makes
systemd ignore the line or reject the unit. In a real root shell `systemd-analyze verify
/etc/systemd/system/backup.service` reports problems; here, read the file by hand and remember that
section names and directive names are **case-sensitive**.
:::

:::exam "Exam tip — systemctl and unit files"
Short questions usually ask *"What is a systemd unit? Name four types."*, *"Write a service unit that
runs a script at boot"*, and *"Differentiate start and enable"*. Say: a unit is a configuration
resource described by a file whose suffix is its type (`.service`, `.socket`, `.target`, `.timer`,
`.mount`, …). `start` only starts it now; `enable` wires it into a target's `.wants/` so it starts
at boot, and `enable --now` does both. Mention `[Unit]`, `[Service]` with `ExecStart=`, and
`[Install]` with `WantedBy=multi-user.target`.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What are the three main sections of a service unit file, and which one holds `ExecStart=`?
2. What is the difference between `After=network.target` and `Wants=network.target`?
3. Which directory should hold a unit file you wrote yourself?
4. What does `systemctl enable --now backup.timer` do that `systemctl start backup.timer` does not?
5. You changed `ExecStart=` in a unit file. Which command must run before `systemctl restart`?
:::
