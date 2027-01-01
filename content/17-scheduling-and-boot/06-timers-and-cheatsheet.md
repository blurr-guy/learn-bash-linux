:::why "cron is not the only scheduler on a modern Linux box"
cron is simple and everywhere, but it has no logging of its own, no catch-up for a laptop that was
asleep, and no dependency on other services. systemd **timers** solve those problems using the same
unit system that runs your services; `at` handles one-off jobs; `chage` schedules account expiry.
Knowing which tool fits which job — and being able to read all three file formats — is what
"scheduling" means in practice.
:::

## systemd timers: a `.timer` next to a `.service`

A **systemd timer** is a unit that activates another unit on a schedule. The convention is two
files with the same stem in `/etc/systemd/system/`:

```text
/etc/systemd/system/backup.service    what to run (Type=oneshot)
/etc/systemd/system/backup.timer      when to run backup.service
```

When the timer fires at 02:15, systemd starts `backup.service` exactly as if you had run
`systemctl start backup.service`, which means the output goes to the journal and the exit status is
recorded.

### The timer unit

```ini
[Unit]
Description=Nightly backup timer

[Timer]
OnCalendar=*-*-* 02:15:00
Persistent=true

[Install]
WantedBy=timers.target
```

| Directive | Meaning |
|---|---|
| `OnCalendar=` | Wall-clock schedule in calendar syntax (below) |
| `OnBootSec=`, `OnStartupSec=` | Relative to boot / to systemd starting |
| `OnUnitActiveSec=`, `OnUnitInactiveSec=` | Relative to when the unit last ran / stopped |
| `Persistent=true` | If the machine was off at the scheduled time, run the job as soon as possible after boot |
| `AccuracySec=` | How much slack systemd may add to save power (default 1 minute) |
| `Unit=` | Which unit to activate (default: same name with `.service`) |
| `WantedBy=timers.target` | So `systemctl enable` makes the timer active at boot |

```transcript
$ printf '[Unit]\nDescription=Nightly backup timer\n\n[Timer]\nOnCalendar=*-*-* 02:15:00\nPersistent=true\n\n[Install]\nWantedBy=timers.target\n' > backup.timer
$ grep -E '^(OnCalendar|Persistent|WantedBy)=' backup.timer
OnCalendar=*-*-* 02:15:00
Persistent=true
WantedBy=timers.target
$ date -u -d '2026-12-19 02:15:00 UTC' '+%F %T %Z'
2026-12-19 02:15:00 UTC
```

The **stem rule** is the first thing to check when a timer does not run:

```transcript
$ printf 'backup.timer\nbackup.service\n' > pair.txt
$ cut -d. -f1 pair.txt | sort -u
backup
```

If the files are named `backup.timer` and `backups.service`, the timer starts nothing unless it has
an explicit `Unit=backups.service`. Keep the stems identical and the pairing is automatic.

### OnCalendar expressions

The calendar format is `DayOfWeek Year-Month-Day Hour:Minute:Second`, where each part may be `*`,
a number, a list or a range. `*` in a larger unit means "every value of that unit":

| Schedule | OnCalendar value |
|---|---|
| Every day at 02:15:00 | `*-*-* 02:15:00` |
| Every Monday at 09:30:00 | `Mon *-*-* 09:30:00` (or `*-*-* 09:30:00` with `Mon`) |
| Every 10 minutes | `*:0/10` (minute 0, 10, 20, 30, 40, 50) |
| First day of every month at midnight | `*-*-01 00:00:00` |
| Every hour at minute 5 | `*-*-* *:05:00` |
| Shortcut for daily | `daily` (also `hourly`, `weekly`, `monthly`, `yearly`) |

The weekday goes **first**, before the date, and uses English abbreviations (`Mon`, `Tue`, `Wed`,
`Thu`, `Fri`, `Sat`, `Sun`). The minute step `*:0/10` means "every 10th minute starting at 0",
which is the same idea as cron's `*/10` — the difference is where the step is written.

### Managing timers with systemctl

Timers are enabled like any other unit, with `timers.target` in `WantedBy=`. The diagnostic command
is `list-timers`:

```text
# install the pair and start the timer now
systemctl daemon-reload
systemctl enable --now backup.timer

# show active timers, when they last ran and when they fire next
systemctl list-timers
systemctl list-timers --all

# check one timer and the service it triggers
systemctl status backup.timer
systemctl list-timers backup.timer

# check that the calendar expression parses, and see its next elapse
systemd-analyze calendar '*-*-* 02:15:00'
systemd-analyze calendar 'Mon *-*-* 09:30:00'
```

`systemctl enable backup.timer` creates the symlink
`/etc/systemd/system/timers.target.wants/backup.timer → /etc/systemd/system/backup.timer`. The
service needs no `[Install]` section of its own when only the timer starts it, but keeping
`WantedBy=multi-user.target` on the service is harmless and lets you start it manually.

## Choosing between cron and systemd timers

Both can run "backup at 2:15 every night". The differences decide the choice:

| Question | cron | systemd timer |
|---|---|---|
| Where is the schedule? | crontab line (5 fields) | `.timer` file (`OnCalendar=`) |
| Where does output and exit status go? | mail (often unread) or your own redirection | the journal, linked to the unit (`journalctl -u backup.service`) |
| Runs missed while the machine was off? | no (needs `anacron`) | yes with `Persistent=true` |
| Dependencies on network/mounts? | no built-in support | `After=`, `Wants=`, `Requires=` in the service |
| Resource limits, sandboxing, environment? | minimal (`PATH=` line, script handles the rest) | systemd directives (`User=`, `Environment=`, `ProtectSystem=`) |
| Logging of each invocation? | cron daemon log line only | full journal entry with exit code |
| Random delay to spread load? | no (or script uses `sleep`) | `RandomizedDelaySec=` |
| Available on every UNIX-like system? | yes, including macOS and BSD | systemd Linux only |
| Easiest for a student on a shared server? | yes: `crontab -e` | needs root to write `/etc/systemd/system` |
| One-line schedule? | yes | needs two files and `daemon-reload` |

A good rule for the exam and for real work: **use cron for simple user-owned periodic jobs on any
UNIX; use a systemd timer when you already manage the service with systemd, need the job's log in
the journal, need catch-up after downtime, or need the job to wait for the network.**

## One-off jobs: `at` and `batch`

cron repeats; **`at`** runs a command **once** at a specified time. It is provided by the `at`
package and `atd` daemon, which many minimal and container systems (including this lab machine) do
not install. The commands below are illustrative; if `at` is not present the shell reports
`at: command not found`, and the lab exercises never require it.

```text
# run a command once at 15:30 today (type commands, then Ctrl+D)
at 15:30
at> /usr/local/bin/send-report.sh
at> Ctrl+D

# run a script once, one hour from now
at now + 1 hour -f /usr/local/bin/send-report.sh

# same with an echo pipe
echo '/usr/local/bin/send-report.sh' | at 15:30

# list pending jobs and remove job number 3
atq
atrm 3

# run a job when the system load is low enough
batch < /usr/local/bin/heavy-job.sh
```

- Jobs are stored in `/var/spool/cron/atjobs/` (Debian) and run by `atd`.
- `atq` lists your pending jobs; `atrm N` cancels one. `at -l` and `at -r` are synonyms.
- `at` queues are named by single letters (`at -q b`), and `batch` is the `b` queue that waits for
  a low load average.
- Output and errors are mailed to you (same mail problem as cron); redirect or log inside the
  script.
- Under systemd, `atd` is `atd.service`; without it, use `systemd-run --on-active="1h" COMMAND`
  for a transient one-shot timer.

## Scheduling account expiry with `chage`

Module 05 introduced `/etc/shadow`, where the password-age fields live. The **`chage`** command
(change aging) edits those fields safely:

```text
chage -M 90 -m 1 -W 7 priya     # max 90 days, min 1 day, warn 7 days before expiry
chage -l priya                  # show the policy and dates for priya
chage -d 0 priya                # force a password change at next login
chage -E 2027-03-31 priya       # expire the account on a fixed date
```

| Option | Shadow field | Meaning |
|---|---|---|
| `-m DAYS` | 4 (min) | Minimum days between password changes |
| `-M DAYS` | 5 (max) | Maximum password age before a change is required |
| `-W DAYS` | 6 (warn) | Days of warning before expiry |
| `-I DAYS` | 7 (inactive) | Days after expiry before the account is disabled |
| `-E DATE` | 8 (expire) | Absolute account-expiry date (`YYYY-MM-DD`) |
| `-d DATE` | 3 (last change) | Last password-change date, counted from 1970-01-01; `0` forces a change |

That is the scheduling connection: `chage -M 90 -m 1 -W 7` is itself a time policy applied to a
user account by the login system. You can see the stored values in `/etc/shadow` (root only):
fields 3–8 are, in order, last change, minimum, maximum, warn, inactive, expire.

```transcript
$ printf 'priya:$6$example$hash:19700:1:90:7:::\n' > shadow
$ awk -F: '{ print "last change: " $3 ", min: " $4 ", max: " $5 ", warn: " $6 }' shadow
last change: 19700, min: 1, max: 90, warn: 7
```

Field 3 is a day number: 19700 days after 1 January 1970. The policy in the example above is
exactly `chage -M 90 -m 1 -W 7 priya`. In `/etc/login.defs` the defaults are `PASS_MAX_DAYS`,
`PASS_MIN_DAYS` and `PASS_WARN_AGE`.

:::warning "chage is an administrative command"
Reading another user's aging information and changing it both require root, and `/etc/shadow` is
readable only by root. For your own account `chage -l "$USER"` works as an ordinary user. In this
lab you parse fixed shadow-format examples; do not edit `/etc/shadow` or run `chage` on real
accounts.
:::

## Cheat sheet

### Boot and init

| Task | Command |
|---|---|
| Kernel command line of the running system | `cat /proc/cmdline` |
| Kernel ring buffer | `dmesg`, `journalctl -k` |
| Kernel / initramfs images | `ls /boot` |
| GRUB settings to edit | `/etc/default/grub`, then `update-grub` |
| Current SysV runlevel | `runlevel`, `who -r` |
| Default systemd target | `systemctl get-default` |
| Switch target now | `systemctl isolate multi-user.target` |
| Set default target | `systemctl set-default multi-user.target` |
| Rescue / emergency mode at boot | add `systemd.unit=rescue.target` or `emergency.target` to kernel line |

### systemd units

| Verb | Effect |
|---|---|
| `systemctl status NAME` | active state, PID, recent logs, exit code |
| `systemctl start NAME` / `stop NAME` / `restart NAME` | act now |
| `systemctl enable NAME` / `disable NAME` | wire into / remove from boot |
| `systemctl enable --now NAME` | enable and start in one step |
| `systemctl is-active NAME` / `is-enabled NAME` | one-word state |
| `systemctl list-units [--type=service]` | loaded units |
| `systemctl list-unit-files` | installed unit files and enablement |
| `systemctl list-timers [--all]` | timers: last run, next run |
| `systemctl cat NAME` / `edit NAME` | show unit + drop-ins / override |
| `systemctl daemon-reload` | re-read unit files after edits |
| `systemctl mask NAME` | make a unit impossible to start |

Unit file skeleton (`.service`):

```ini
[Unit]
Description=Short human description
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/abs/path/to/program
User=backup

[Install]
WantedBy=multi-user.target
```

### Logs

| Task | Command |
|---|---|
| Last entries of a unit | `journalctl -u NAME -n 50 --no-pager` |
| Follow a unit | `journalctl -u NAME -f` |
| This boot only | `journalctl -b` (previous: `-b -1`) |
| Time window | `journalctl --since "2026-12-19 02:00" --until "2026-12-19 03:00"` |
| Errors only | `journalctl -p err -b` |
| Kernel only | `journalctl -k` |
| Cron on Debian/Ubuntu | `grep CRON /var/log/syslog` |
| Cron on RHEL/Fedora | `grep CRON /var/log/cron` (or `journalctl -u cron`) |

### Scheduling

| Task | cron | systemd timer |
|---|---|---|
| Every day 02:15 | `15 2 * * * CMD` | `OnCalendar=*-*-* 02:15:00` |
| Every Monday 09:30 | `30 9 * * 1 CMD` | `OnCalendar=Mon *-*-* 09:30:00` |
| Every 10 minutes | `*/10 * * * * CMD` | `OnCalendar=*:0/10` |
| First of month 00:00 | `0 0 1 * * CMD` | `OnCalendar=*-*-01 00:00:00` |
| Edit / list / remove | `crontab -e` / `-l` / `-r` | `systemctl edit` / `list-timers` / `disable --now` |
| Pause for downtime | missed | `Persistent=true` catches up |
| Logs | `grep CRON /var/log/syslog` | `journalctl -u NAME.service` |
| One-off | `at` (if installed) | `systemd-run --on-active=…` |

Field ranges reminder: minute 0–59, hour 0–23, day-of-month 1–31, month 1–12, day-of-week 0–7
(0 and 7 = Sunday). Escape `%` as `\%` in crontab commands.

## Checkpoint answers

### Section 01 — Boot sequence

1. Firmware (BIOS/UEFI) → bootloader (GRUB) → kernel → initramfs → init (SysV init or systemd).
2. The kernel image (`vmlinuz`) and the initial RAM filesystem (`initrd.img` / initramfs).
3. Because the kernel needs the disk, LVM or encryption drivers to mount the root — and those
   drivers (modules) normally live on the root filesystem. The initramfs provides them in RAM so
   the real root can be found and mounted.
4. **systemd** is PID 1; the executable is `/sbin/init` (usually a symlink to
   `/lib/systemd/systemd`).
5. UEFI boots EFI executables from a FAT EFI System Partition and supports GPT and Secure Boot;
   BIOS boots the first sector of a disk (MBR) in 16-bit mode.

### Section 02 — Runlevels and targets

1. **Runlevel 1** (or `S`/`s`) is single-user; **runlevel 0** halts the machine.
2. `S` means start; `20` is the order number — scripts with lower numbers run first when entering
   runlevel 3.
3. Runlevel 3 → `multi-user.target`; runlevel 1 → `rescue.target`.
4. `systemctl get-default` shows the default; `systemctl set-default TARGET` changes it.
5. It runs as root, late, with no dependency or logging framework, is disabled or missing on many
   systemd systems, and hides what it does; write a unit with `After=` and `ExecStart=` instead.

### Section 03 — systemd units and systemctl

1. `[Unit]`, `[Service]`, `[Install]`; `ExecStart=` belongs in `[Service]`.
2. `After=network.target` only orders the start if the network unit is started; `Wants=network.target`
   actually pulls the network target in as a dependency. Use both to start the network and wait
   for it.
3. `/etc/systemd/system/`.
4. `enable` creates the symlinks in `timers.target.wants/` so the timer is active at every boot;
   `start` only starts it now. `enable --now` does both.
5. `systemctl daemon-reload`.

### Section 04 — Logs

1. Debian/Ubuntu: `/var/log/syslog`; RHEL/Fedora: `/var/log/messages`.
2. `-b` limits to the current boot; `-u UNIT` limits to one unit.
3. It shows the last entries of the cron unit and keeps printing new lines as cron logs them (stop
   with `Ctrl+C`).
4. `journalctl -p err --since today` (or `--since "2026-12-19 00:00:00" -p err`).
5. Whether cron logged a `CMD` line for the job (`grep CRON /var/log/syslog` or
   `journalctl -u cron`), and whether the job's own output was redirected to a log you can read.
   Also check PATH/absolute paths, permissions, time zone and the schedule.

### Section 05 — cron

1. minute (0–59), hour (0–23), day of month (1–31), month (1–12), day of week (0–7, 0 and 7 =
   Sunday).
2. `15 2 * * * /usr/local/bin/backup.sh`.
3. It means every 10th value of the minute field: minutes 0, 10, 20, 30, 40 and 50 of every hour.
   It does **not** mean only minute 10; `10 * * * *` would be "10 minutes past every hour".
4. A user-crontab line has five schedule fields followed directly by the command. A line in
   `/etc/crontab` (and `/etc/cron.d/*`) has a **user name** between the schedule and the command:
   `15 2 * * * root /usr/local/bin/backup.sh`.
5. Cron turns an unescaped `%` into a newline and sends what follows it as standard input. Escape
   it as `\%` (`date +\%F`) or put the command in a script.
6. `crontab -l` lists it; `crontab -r` deletes it (use `crontab -i -r` to be prompted).

### Section 06 — Timers and at

1. It is a `.timer` unit that activates a matching `.service` unit (same file-name stem, or an
   explicit `Unit=`).
2. `OnCalendar=*-*-* 02:15:00`, `Persistent=true`, `WantedBy=timers.target` in `[Install]`.
3. `Persistent=true` makes systemd run the job soon after boot if the machine was off when the
   timer should have fired.
4. Use a systemd timer when the job depends on other units (network, mounts), when you want the
   output and exit status in the journal and catch-up after downtime, or when you already manage
   the service with systemd. Use cron for simple user-owned jobs, especially on systems without
   systemd or when you do not have root.
5. `chage -M 90 -m 1 -W 7 priya`: maximum password age 90 days, minimum 1 day between changes,
   warning 7 days before expiry. `-l` shows the policy.
6. A systemd timer needs two units (`.timer` and `.service`) and `daemon-reload`; a cron job is one
   line. Timers run missed jobs when `Persistent=true`, log to the journal, and can order after
   other units; cron is simpler and portable.

## Where to go next

You can now explain how Linux reaches a login prompt, what each target and unit does, how to find
the log line that explains a failed boot or job, and how to schedule work with cron, timers or
`at`. Next, module 18 looks at the network those scheduled jobs talk to: addresses, ports, DNS and
the configuration files under `/etc`.

**Practice time.** Take the quiz, then work through the six exercises in
`workspace/17-scheduling-and-boot/`. They parse crontabs, generate schedule lines, audit bad jobs,
mock systemd units and compute next run times — all on fixed inputs, with no need to touch the
real scheduler.

:::tip "Before you close the terminal"
Run this read-only self-test; every command here is safe on any system:

```bash
cat /proc/cmdline
systemctl get-default
grep -v '^#' /etc/hosts | head
crontab -l 2>&1 | head
date -u -d '2026-12-19 02:15:00' '+%F %T'
```

If `crontab -l` says `no crontab for …`, that is a normal answer on a fresh account — it means you
have not installed any jobs yet, not that the command is broken.
:::
