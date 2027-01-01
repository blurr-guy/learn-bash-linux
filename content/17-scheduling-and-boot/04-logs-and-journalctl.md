:::why "A scheduled job that failed silently is the hardest bug to find"
"Cron did not run my script" is almost never true. Cron ran the script; the script failed, and the
only evidence is in a log line you have not looked at yet. The same is true for a service that will
not start: systemd records the exit code and the last lines of output. This section shows you where
those records are — classic text logs and the systemd journal — and the handful of `journalctl`
options that answer "what happened, when, and for which unit?".
:::

## Two kinds of logs

Linux systems produce two overlapping streams of diagnostic messages:

| Source | Examples | Where it ends up |
|---|---|---|
| Kernel | hardware probes, driver errors, OOM kills, disk errors | kernel ring buffer (`dmesg`) and the journal; also `/var/log/kern.log` on many systems |
| User-space daemons | `sshd`, `cron`, `systemd`, your service | the systemd journal; text files under `/var/log` if a syslog daemon or rsyslog is installed |

On a systemd distribution, `journald` collects almost everything into a binary journal under
`/run/log/journal` (volatile, lost on reboot unless persistent storage is enabled in
`/var/log/journal`). Many distributions still run `rsyslog` in addition, which writes the classic
plain-text files:

| File (Debian/Ubuntu) | File (RHEL/Fedora) | Contents |
|---|---|---|
| `/var/log/syslog` | `/var/log/messages` | General system messages, including **cron** |
| `/var/log/auth.log` | `/var/log/secure` | Logins, `sudo`, `su`, `sshd` authentication |
| `/var/log/kern.log` | `/var/log/dmesg` or `journalctl -k` | Kernel messages |
| `/var/log/dpkg.log` | `/var/log/dnf.log` | Package installs and upgrades |
| `/var/log/cron` | `/var/log/cron` | Cron messages on RHEL-style systems |

The rule of thumb for the exam: **Debian/Ubuntu → `/var/log/syslog`, RHEL/Fedora → `/var/log/messages`**,
and cron messages are tagged `CRON`. Do not assume every one of these files exists on every machine:
journal-only systems may have no `/var/log/syslog` at all.

## Reading a syslog-style log line

A traditional log line has a fixed shape:

```text
Dec 19 02:15:01 lab CRON[412]: (root) CMD (/usr/local/bin/backup.sh)
│         │        │   │      │   │
│         │        │   │      │   └─ message: what happened
│         │        │   │      └───── PID of the process that logged
│         │        │   └──────────── program / tag (CRON, sshd, kernel, systemd)
│         │        └──────────────── host name
│         └───────────────────────── time (no year! syslog uses the current year)
└─────────────────────────────────── month and day
```

A worked example with `grep` and `awk`:

```transcript
$ printf 'Dec 19 02:15:01 lab CRON[412]: (root) CMD (/usr/local/bin/backup.sh)\nDec 19 02:15:02 lab backup[413]: finished ok\nDec 19 03:00:01 lab sshd[500]: Accepted publickey for student from 192.0.2.20 port 51000 ssh2\n' > syslog.txt
$ grep CRON syslog.txt
Dec 19 02:15:01 lab CRON[412]: (root) CMD (/usr/local/bin/backup.sh)
$ awk '/CRON/ { print $3 }' syslog.txt
02:15:01
$ grep -c 'sshd' syslog.txt
1
```

Because the lines are plain text, the tools from modules 07–11 work directly:

```bash
# did cron run my job, and when?
grep CRON /var/log/syslog
grep CRON /var/log/syslog | tail -n 20
grep 'backup.sh' /var/log/syslog

# what did the job print?
grep 'CRON.*backup.sh' /var/log/syslog

# follow new lines as they arrive (stop with Ctrl+C)
tail -f /var/log/syslog
```

:::tip "Cron does not email you on a lab machine"
Cron mails a job's output to the job's owner using a local mail system. On servers and lab machines
there may be no mail transfer agent, so failures vanish. Make every cron job log its own output:
`/usr/local/bin/backup.sh >> /var/log/backup.log 2>&1` or, better, have the script write to a log
file and keep its output empty on success.
:::

## The systemd journal

`journalctl` reads the binary journal. Its real power comes from **structured fields**: each entry
knows the unit, PID, UID, boot ID, priority and timestamp it belongs to, so you can filter without
regexes. `journalctl` without arguments dumps the whole journal, oldest first, through a pager — the
forms below are the ones you will use daily.

| Option | Meaning | Example |
|---|---|---|
| `-u UNIT` / `--unit=UNIT` | Only entries from that unit | `journalctl -u cron` |
| `-f` / `--follow` | Show the end of the journal, then keep printing new lines | `journalctl -u ssh -f` |
| `-b` / `--boot` | Only the current boot; `-b -1` is the previous boot, `--list-boots` lists them | `journalctl -b -u backup.service` |
| `--since=` / `--until=` | Time range; accepts `"2026-12-19 00:00:00"`, `today`, `yesterday`, `"2 hours ago"` | `journalctl --since "2026-12-19 02:00" --until "2026-12-19 03:00"` |
| `-n N` / `--lines=N` | Last N entries, `-n 50`, or `-n all` | `journalctl -n 20` |
| `-p PRIO` | Priority filter: `0` emerg … `3` err, `4` warning, `6` info, `7` debug | `journalctl -p err -b` |
| `-k` / `--dmesg` | Kernel messages only | `journalctl -k -b` |
| `-r` / `--reverse` | Newest first | `journalctl -u cron -n 10 -r` |
| `--no-pager` | Print to standard output instead of a pager | `journalctl -u cron --no-pager` |
| `_PID=123` | Filter by any structured field | `journalctl _PID=412` |

A real session looks like this (display-only output — the exact lines depend on your machine and
its clock):

```text
$ journalctl -u cron -n 3 --no-pager
Dec 19 02:15:01 lab cron[412]: (root) CMD (/usr/local/bin/backup.sh)
Dec 19 03:00:01 lab cron[412]: (student) CMD (/usr/local/bin/health-check.sh)
Dec 19 04:00:01 lab cron[412]: pam_unix(cron:session): session closed for user student

$ journalctl -b -u backup.service
Dec 19 02:15:01 lab systemd[1]: Starting Nightly backup...
Dec 19 02:15:04 lab backup.sh[413]: copied 1842 files
Dec 19 02:15:04 lab systemd[1]: Finished Nightly backup.

$ journalctl --since "2026-12-19 02:00:00" --until "2026-12-19 03:00:00" -p err
Dec 19 02:40:12 lab kernel: I/O error, dev sdb, sector 123456
```

Notice that a service's log is shown under the **unit name** (`backup.service`) once it runs under
systemd, while a cron job appears under the **cron unit** (`cron.service`) because the `cron`
daemon is the process that launches it.

### The journal and the `cron` service

On a systemd machine, the cron daemon itself is a unit, usually `cron.service` (Debian/Ubuntu) or
`crond.service` (RHEL/Fedora). To see what it has been doing:

```bash
# last lines from the cron daemon, newest last
journalctl -u cron -n 30 --no-pager

# follow cron in real time while testing a schedule
journalctl -u cron -f

# everything cron logged during this boot
journalctl -b -u cron

# what happened on the previous boot?
journalctl --list-boots
journalctl -b -1 -u cron
```

If the unit has a slightly different name, find it with `systemctl list-units | grep -i cron` or
`systemctl status cron`.

:::note "The journal is not automatically permanent"
By default `journald` may keep logs only in memory (`/run/log/journal`). After a reboot, old entries
are gone. Creating the directory `/var/log/journal` (or setting `Storage=persistent` in
`/etc/systemd/journald.conf`) makes the journal persistent across boots; `journalctl --disk-usage`
shows how much space it uses and `journalctl --vacuum-time=14d` trims it. Text files in `/var/log`
are rotated by `logrotate`.
:::

## A systematic log-reading routine

When a scheduled job or service misbehaves, work from the outside in:

1. **Confirm the scheduler ran it.** For cron: `grep CRON /var/log/syslog` or
   `journalctl -u cron --since today`. You should see `(user) CMD (command)`.
2. **Confirm the exit status.** Under systemd, `systemctl status NAME` shows the last exit code
   and `journalctl -u NAME` shows the output. Under cron, the only record is what the job itself
   wrote to a log or mailed.
3. **Check the environment.** A bare command name fails if it is not on cron's `PATH`; a relative
   path fails if cron's working directory is `$HOME`. Run the command with an absolute path and
   absolute file arguments.
4. **Check permissions.** Cron runs user jobs as that user. A script outside the user's home that
   is not readable/executable fails with `Permission denied` in the log (or silently, if nothing
   was logged).
5. **Check the time.** Log timestamps use the system time zone unless configured otherwise; a job
   that ran at 02:15 UTC when you expected local time looks like a missed run.
6. **Check for overlapping runs.** A job that takes longer than its interval can pile up copies;
   use a lock (`flock`) or a longer interval.

:::mistake "Chasing the wrong log file"
You run `grep CRON /var/log/syslog` on a Fedora box and get `No such file or directory`; the cron
messages are in `/var/log/cron` or the journal. On a journal-only system `/var/log/syslog` may not
exist at all. Use `journalctl -u cron` when the text file is missing, and remember the pair
**syslog/messages** for Debian vs RHEL.
:::

:::mistake "Reading journalctl without a pager escape"
`journalctl -u cron` opens a pager: `q` quits, `Space` scrolls, `/word` searches. In a script or
pipe the pager is skipped automatically. If the output seems to "hang" in an interactive shell, you
are probably inside the pager; press `q`. Use `--no-pager` when you want plain output.
:::

:::exam "Exam tip — logs and journalctl"
Questions are usually practical: *"Which command shows messages from a single service?"*
(`journalctl -u SERVICE`), *"Show kernel messages from this boot"* (`journalctl -k -b` or `dmesg`),
*"Where does cron log on Debian/Ubuntu?"* (`/var/log/syslog`, tag `CRON`), *"What does `journalctl
-f` do?"* (follow new entries like `tail -f`). Remember that `-b` means *this boot*, `--since` and
`--until` take a date or a relative phrase, and `-p err` filters by priority.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which file holds general system messages on Debian/Ubuntu, and which on RHEL/Fedora?
2. Which `journalctl` option limits output to the current boot? To one unit?
3. What does `journalctl -u cron -f` show?
4. How do you show only error-priority journal entries since midnight?
5. A cron job writes nothing to any log. Name two things you would check first.
:::
