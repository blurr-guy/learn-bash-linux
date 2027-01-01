:::why "The backup that runs at 2:15 AM is the one nobody is awake to start"
Servers do their housekeeping while you sleep: backups, certificate renewals, log rotation, report
generation. **cron** is the classic UNIX scheduler that starts a command at a wall-clock time you
describe in five fields. It is also the place where small mistakes — a bare command name, an
unescaped `%`, a wrong day-of-week number — cause jobs to fail silently for months. Learn the
format cold; exam questions and real outages both come from those five fields.
:::

## What cron is

`cron` is a daemon (`cron.service` on Debian/Ubuntu, `crond.service` on RHEL/Fedora) that wakes up
once a minute, reads the crontabs, and starts any command whose schedule matches the current minute.
It is not a real-time timer: if the machine is off or overloaded at that minute, the run is simply
missed (the `anacron` service exists to catch up on daily jobs for machines that are not always on).

There are several places schedules live:

| Location | Format | Whose jobs |
|---|---|---|
| User crontab (`crontab -e`), stored under `/var/spool/cron/crontabs/USER` (Debian) or `/var/spool/cron/USER` (RHEL) | 5 fields + command | That user |
| `/etc/crontab` | 5 fields + **user** + command | System-wide |
| `/etc/cron.d/NAME` | Same as `/etc/crontab` (user field included) | System-wide drop-in files |
| `/etc/cron.hourly/`, `/etc/cron.daily/`, `/etc/cron.weekly/`, `/etc/cron.monthly/` | executable scripts, no schedule line | Debian/Ubuntu `run-parts` jobs |
| `/var/spool/cron/atjobs/` | one-off jobs from `at` (not cron) | see section 06 |

The **user crontab has no user field** — the file belongs to a user, so the owner *is* the user.
`/etc/crontab` and files in `/etc/cron.d/` are system files read by root and **must** name the user
to run as. Confusing the two is a classic exam trap.

## Crontab command line

```text
crontab [-u user] file      replace the crontab with the contents of file
crontab [-u user] -l        list (-l) the current crontab
crontab [-u user] -e        edit the crontab in $EDITOR (opens a temporary copy)
crontab [-u user] -r        remove the whole crontab (irreversible)
crontab [-u user] -i -r     remove after asking "are you sure?"
```

- `crontab -e` opens your crontab in `$VISUAL`/`$EDITOR` (often `vi`). On save it validates the
  file and installs it; a syntax error stops the install. If no crontab exists yet, `-e` starts
  from an empty template.
- `crontab -l` prints the current crontab to standard output. If none exists it says
  `no crontab for USER`.
- `crontab -r` deletes everything with no confirmation unless you add `-i`. It is the most
  destructive cron command: a stray space (`crontab -r` instead of `-l`) wipes every job. Back up
  first: `crontab -l > ~/cron.backup`.
- `crontab myjobs.txt` (or `crontab < myjobs.txt`) installs a file as your crontab, replacing the
  old one. This is how configuration-management tools deploy jobs.
- `-u USER` lets root inspect or edit another user's crontab; ordinary users cannot use it.

## The five schedule fields

Each job line is six or more whitespace-separated fields. The first five are the schedule; the rest
is the command:

```text
┌───────────── minute        (0–59)
│ ┌─────────── hour          (0–23)
│ │ ┌───────── day of month  (1–31)
│ │ │ ┌─────── month         (1–12, or jan–dec)
│ │ │ │ ┌───── day of week   (0–7, or sun–sat; 0 and 7 are Sunday)
│ │ │ │ │
│ │ │ │ │   command with arguments
* * * * *   /usr/local/bin/backup.sh
```

Each field accepts a **value**, a **list** (`1,15`), a **range** (`1-5`), a **step** (`*/10`,
`5-55/10`), or `*` meaning every value. Month and weekday also accept three-letter English names
(`jan`, `mon`), case-insensitively. Some crons accept `?` or `L`/`W` from Quartz or systemd's
extensions, but do not rely on them in portable scripts; the classic five fields are the ones to
memorise.

Day of week numbers used by every POSIX cron:

| Day | Number | Name |
|---|---:|---|
| Sunday | 0 or 7 | `sun` |
| Monday | 1 | `mon` |
| Tuesday | 2 | `tue` |
| Wednesday | 3 | `wed` |
| Thursday | 4 | `thu` |
| Friday | 5 | `fri` |
| Saturday | 6 | `sat` |

### Four common schedules

Here are four frequently used schedules. Written as user-crontab lines:

| Plain English | Schedule | Crontab line |
|---|---|---|
| Every day at **2:15 AM** | minute 15, hour 2, every day | `15 2 * * * /usr/local/bin/backup.sh` |
| Every **Monday at 9:30 AM** | minute 30, hour 9, weekday 1 | `30 9 * * 1 /usr/local/bin/weekly-report.sh` |
| **Every 10 minutes** | minute step `*/10`, every hour | `*/10 * * * * /usr/local/bin/health-check.sh` |
| **First of the month at midnight** | minute 0, hour 0, day-of-month 1 | `0 0 1 * * /usr/local/bin/monthly-invoice.sh` |

```transcript
$ printf '# m h dom mon dow command\n15 2 * * * /usr/local/bin/backup.sh\n30 9 * * 1 /usr/local/bin/weekly-report.sh\n*/10 * * * * /usr/local/bin/health-check.sh\n0 0 1 * * /usr/local/bin/monthly-invoice.sh\n' > crontab.txt
$ grep -v '^#' crontab.txt | awk 'NF { print "job:", $1, $2, $3, $4, $5, "->", $6 }'
job: 15 2 * * * -> /usr/local/bin/backup.sh
job: 30 9 * * 1 -> /usr/local/bin/weekly-report.sh
job: */10 * * * * -> /usr/local/bin/health-check.sh
job: 0 0 1 * * -> /usr/local/bin/monthly-invoice.sh
$ awk 'NF && $1 !~ /^#/ { if (NF < 6) print NR ": short"; else print NR ": ok" }' crontab.txt
2: ok
3: ok
4: ok
5: ok
```

`*/10` is **not** "run at 10 minutes past the hour". It means *every 10th value of the minute
field*: minutes 0, 10, 20, 30, 40 and 50. `*/5` gives 0, 5, 10, …, 55. If you want 10 past each hour
use `10 * * * *`. A step with an offset such as `2-58/15` means starting at 2, every 15: 2, 17, 32, 47.

:::note "Day-of-month AND day-of-week: the OR rule"
When both the day-of-month and day-of-week fields are restricted (neither is `*`), cron runs the job
if **either** matches. `0 0 1 * 1` runs on the first of the month *and* on every Monday,
not only when the first falls on a Monday. To require both, use two different mechanisms or write
the condition inside the script. If one field is `*`, the other decides alone.
:::

### Shortcuts and special strings

Most crons (Vixie cron, Debian, RHEL, BusyBox) also accept these Vixie extensions in place of the
five fields:

| String | Equivalent |
|---|---|
| `@reboot` | once, when the daemon starts (not reliable as a boot hook under systemd) |
| `@yearly` / `@annually` | `0 0 1 1 *` |
| `@monthly` | `0 0 1 * *` |
| `@weekly` | `0 0 * * 0` |
| `@daily` / `@midnight` | `0 0 * * *` |
| `@hourly` | `0 * * * *` |

They are convenient but not POSIX; exam answers should give the five-field form.

## Escaping `%` and other command-field surprises

In the command field, cron treats an **unescaped `%` as a newline**. Everything after the first
unescaped `%` is sent to the command as standard input. This comes from the historical habit of
piping text into jobs. It means:

```text
0 6 * * * /usr/bin/logger "date=%F"        # WRONG: cron cuts the line at %; logger gets date=
0 6 * * * /usr/bin/logger "date=\%F"       # right: the command sees a literal %
0 4 * * * /usr/local/bin/report.sh "100\% done"   # \% passes a percent sign
```

`printf`-style `%` letters in `date +%F` are the most common victim: `0 6 * * * /usr/bin/date
+\%F > /tmp/stamp` is needed, or better, put the command in a script where cron does not interpret
it. Other characters are literal: single and double quotes work as in the shell, but redirections
and pipes are interpreted by `/bin/sh`, not by your interactive Bash. Write `>> log 2>&1` carefully
and keep complex logic in a separate script.

## The cron environment and PATH pitfalls

Cron does not run your shell startup files. It reads `~/.bashrc` only for non-interactive shells
under some configurations, and in practice you should assume **none** of your aliases, functions,
`PATH` additions or exported variables exist. What a job does get:

| Setting | Typical default | Notes |
|---|---|---|
| `SHELL` | `/bin/sh` | Set `SHELL=/bin/bash` at the top if you need Bash syntax |
| `PATH` | `/usr/bin:/bin` (Debian) or `/usr/bin:/bin` | Anything in `/usr/local/bin`, `/snap/bin`, `~/.local/bin` is invisible unless you set `PATH=` |
| `HOME` | the user's home directory | A relative path resolves against `$HOME` for user crontabs |
| `LOGNAME` | the crontab owner | |
| `MAILTO` | the owner | Set `MAILTO=""` to disable mail |

Environment assignments are written one per line **above** the jobs, with no spaces around `=`
(`PATH=/usr/local/bin:/usr/bin:/bin`). They apply to every job below them. The three habits that
prevent almost every "cron did not run" report are:

1. **Use absolute paths** for the script and for every file and command it needs:
   `/usr/local/bin/backup.sh`, `/usr/bin/rsync`, `/var/backups`. A bare `backup.sh` or `rsync` may
   work in your terminal and fail under cron.
2. **Set `PATH` explicitly** at the top of the crontab (or inside the script) if the job calls tools
   from `/usr/local/bin` or `~/.local/bin`.
3. **Redirect output** so failures leave evidence:
   `15 2 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1`.

```text
# good user crontab header
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
MAILTO=""

15 2 * * * /usr/local/bin/backup.sh >> /var/log/lab-backup.log 2>&1
```

:::note "System crontabs are a different shape"
`/etc/crontab` and `/etc/cron.d/*` lines have a **user name between the schedule and the command**:
`15 2 * * * root /usr/local/bin/backup.sh`. If you paste a line from `/etc/crontab` into your user
crontab, cron tries to run a command called `root`. Files in `/etc/cron.d/` must be owned by root,
not group- or world-writable, and their names should contain only letters, digits, underscores and
hyphens (no dot in the name, or `run-parts`/cron may ignore them).
:::

## Checking whether cron ran your job

Because cron itself is a daemon, its own log lines record every command it launches:

```bash
# Debian / Ubuntu: syslog
grep CRON /var/log/syslog | tail -n 20

# RHEL / Fedora: /var/log/cron
tail -n 20 /var/log/cron

# any systemd machine: the cron service's journal
journalctl -u cron -n 30 --no-pager
journalctl -u cron --since "2026-12-19 02:14" --until "2026-12-19 02:20"
```

A successful launch looks like `(student) CMD (/usr/local/bin/health-check.sh)`. If the line is
there but the job's effect is missing, the command ran and failed — read the log file you
redirected its output to. If the line is absent, compare the schedule with the current machine
time and time zone (`date`, `timedatectl`), and check that the crontab file you edited is the one
the daemon reads (`crontab -l`).

```transcript
$ printf '15 2 * * * /usr/local/bin/backup.sh\n30 9 * * 1 /usr/local/bin/weekly-report.sh\n' > jobs.txt
$ awk 'NF { print $1 ":" $2, $6 }' jobs.txt
15:2 /usr/local/bin/backup.sh
30:9 /usr/local/bin/weekly-report.sh
$ awk 'NF { n = split($0, f, " "); if (n != 6) print "line " NR ": expected 6 fields, got " n }' jobs.txt
$ echo "all job lines have 6 fields"
all job lines have 6 fields
```

:::mistake "cron: bad minute / bad hour"
If `crontab -e` refuses to save with `"/tmp/crontab.XXXX": bad minute` or `bad hour`, one of the
first two fields is out of range or not a valid expression. `60 * * * *` (minute 60 does not
exist), `* 24 * * *` (hour 24 does not exist) and `* * * * 8` (weekday 8 does not exist) are the
usual culprits. Valid ranges are minute 0–59, hour 0–23, day 1–31, month 1–12, weekday 0–7.
Remember `*/0` is also invalid: a step cannot be zero.
:::

:::mistake "Bare command works in the terminal, fails under cron"
Your terminal has `PATH=/usr/local/bin:/usr/bin:…` and your shell functions; cron has
`PATH=/usr/bin:/bin` and no startup files. The job logs `backup.sh: command not found` or
`rsync: command not found`, or the mail bounces silently. Fix: absolute paths or an explicit
`PATH=` line at the top of the crontab, and redirect the job's output to a log file so the error
is visible.
:::

:::mistake "Putting a percent sign in date or logger"
`0 6 * * * /usr/bin/date +%F > /srv/stamp` runs `date +` and feeds `F > /srv/stamp` to it as input;
nothing is written to `/srv/stamp`. Escape every percent as `\%`, or move the command into a script
where cron never sees the `%`.
:::

:::exam "Exam tip — cron questions"
Typical questions: *"Explain the five fields of a crontab entry"*, *"Write a crontab entry to run
`/usr/local/bin/backup.sh` at 2:15 AM daily"* (`15 2 * * * /usr/local/bin/backup.sh`), *"every 10
minutes"* (`*/10 * * * * …`), *"every Monday at 9:30 AM"* (`30 9 * * 1 …`), and *"differentiate user
crontab and `/etc/crontab`"* (user count / `user` field). Give field ranges (minute 0–59, hour 0–23,
day 1–31, month 1–12, weekday 0–7 with 0 and 7 = Sunday), mention `crontab -e`, `-l`, `-r`, and note
that `%` must be escaped as `\%` and that cron uses a minimal `PATH`.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Write the five fields of a crontab line, with their ranges.
2. Write a user-crontab line that runs `/usr/local/bin/backup.sh` every day at 2:15 AM.
3. What does `*/10 * * * *` mean? Does it run at minute 10 of every hour?
4. What is the difference between a line in `crontab -e` and a line in `/etc/crontab`?
5. Why does `+%F` in a cron command usually fail, and what is the fix?
6. Which command lists your crontab, and which one deletes it?
:::
