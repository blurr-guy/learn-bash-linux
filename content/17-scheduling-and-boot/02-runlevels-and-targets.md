:::why "Runlevels still matter, even though modern machines use targets"
SysV init and runlevels 0–6 are clean, numbered and easy to examine. Every current Linux distribution you will actually touch uses systemd, which
replaces runlevels with named **targets**. You need both: the runlevel table for the exam, and the
target names to run `systemctl` on a real server without guessing.
:::

## SysV init and runlevels

**SysV init** (System V init) is the traditional UNIX startup scheme. The program `/sbin/init`
reads its configuration from **`/etc/inittab`** and brings the system to a **runlevel** — a
numbered state describing which services should be running.

| Runlevel | Name | What it means |
|---:|---|---|
| 0 | Halt | Shut the system down |
| 1 | Single-user / rescue | One user, minimal services, root shell for repair; no network |
| 2 | Multi-user | Multi-user without network services (on some distributions, same as 3) |
| 3 | Multi-user with networking | Full multi-user text mode; the normal state of a server |
| 4 | Undefined / custom | Reserved for local configuration; rarely used |
| 5 | Multi-user with GUI | Text mode plus display manager (X11/Wayland); the normal desktop state |
| 6 | Reboot | Shut down and restart |
| S or s | Single-user | Alias for runlevel 1 used by some scripts |

Runlevels are changed with `init N` or `telinit N`; the current one is printed by `runlevel` or
`who -r`. Runlevels **0** and **6** are shutdown states: typing `init 0` on a server powers it off.

`/etc/inittab` has colon-separated fields `id:runlevels:action:command`. The famous line chooses
the default runlevel:

```transcript
$ printf 'id:3:initdefault:\nl0:0:wait:/etc/rc.d/rc 0\nl3:3:wait:/etc/rc.d/rc 3\n' > inittab
$ awk -F: '$3 == "initdefault" { print "default runlevel: " $2 }' inittab
default runlevel: 3
$ awk -F: '$3 == "wait" { print "runlevel " $2 " runs " $4 }' inittab
runlevel 0 runs /etc/rc.d/rc 0
runlevel 3 runs /etc/rc.d/rc 3
```

:::note "Where /etc/inittab went"
Modern Debian, Ubuntu, Fedora, RHEL and Arch systems do not use `/etc/inittab`: systemd ignores it
and the file often does not exist. The `initdefault` line above is shown so you can read historical
configurations and exam questions. The modern equivalent of "which runlevel boots by default" is the
target of the `default.target` symlink, usually `graphical.target` on desktops and
`multi-user.target` on servers.
:::

## SysV rc scripts

For each runlevel there is a directory of scripts, traditionally `/etc/rc.d/rc0.d` … `rc6.d` (RHEL
style) or `/etc/rc0.d` … `rc6.d` (Debian style). They are not copies of the service scripts. They
are **symlinks** to the real scripts in **`/etc/init.d/`**, named with a prefix that says whether
to start or stop and in what order:

```text
/etc/init.d/            real service scripts (start | stop | restart | status)
/etc/rc3.d/S20ssh       start ssh at position 20 when entering runlevel 3
/etc/rc3.d/K80cups      stop cups at position 80 when leaving the runlevel
```

`S` means *start*, `K` means *kill* (stop); the two-digit number orders the actions — lower
numbers run first. Entering a runlevel, init runs all `K` scripts then all `S` scripts. On a
systemd distribution `/etc/init.d` still exists for old packages, but most of it is compatibility
shims.

`/etc/rc.local` is a different, simpler thing: a script that the last init script runs at the end
of boot. Administrators used to put custom commands in it so they would run once at every start.
On systemd systems it is disabled by default and you should write a unit instead (section 03); if
a legacy server still uses it, remember it runs **as root**, **late in boot**, and
its exit status matters — end it with `exit 0`.

:::gnu "rc.local is not portable"
Some distributions ship `/etc/rc.local` with no execute bit, some run it through a systemd unit
called `rc-local.service`, and macOS does not use it at all. If you need a command to run at every
boot, a small systemd unit with `After=network-online.target` and a clear `ExecStart=` is easier to
audit and to check with `systemctl status`.
:::

## systemd targets

systemd replaces the numbered runlevels with **targets**: units whose only purpose is to pull in a
group of other units. A target is still just a `.target` file, usually in `/usr/lib/systemd/system/`,
and it can declare `Wants=`, `Requires=` and `After=` relationships. The common ones and their
runlevel equivalents:

| SysV runlevel | systemd target | Result |
|---:|---|---|
| 0 | `poweroff.target` | System powered off |
| 1 / S | `rescue.target` | Single-user mode; root filesystem mounted, basic services, root shell |
| 2, 3, 4 | `multi-user.target` | Full multi-user text mode with networking; no display manager |
| 5 | `graphical.target` | `multi-user.target` plus display manager and GUI |
| 6 | `reboot.target` | System rebooted |
| — | `emergency.target` | Even smaller than rescue: only `/` read-only, almost nothing running |
| — | `default.target` | Alias (symlink) to the target booted by default |

`multi-user.target` is the anchor for servers, `graphical.target` for desktops, and `rescue.target`
or `emergency.target` for repair. `poweroff.target`, `reboot.target` and `halt.target` are the
shutdown targets. `runlevelN.target` symlinks exist for compatibility: `runlevel3.target` points at
`multi-user.target`, `runlevel5.target` at `graphical.target`.

```transcript
$ printf '0 poweroff.target\n1 rescue.target\n3 multi-user.target\n5 graphical.target\n6 reboot.target\n' > targets.txt
$ while read -r level target; do printf 'runlevel %s -> %s\n' "$level" "$target"; done < targets.txt
runlevel 0 -> poweroff.target
runlevel 1 -> rescue.target
runlevel 3 -> multi-user.target
runlevel 5 -> graphical.target
runlevel 6 -> reboot.target
```

## Switching targets at runtime

On systemd the old `init 3` becomes `systemctl isolate multi-user.target`, and the current state is
shown by `systemctl get-default` and `systemctl list-units --type=target`:

```text
# what target boots by default
systemctl get-default
# graphical.target

# list active targets
systemctl list-units --type=target

# switch to text mode right now (stops the GUI units)
systemctl isolate multi-user.target

# change the default for future boots
systemctl set-default multi-user.target
```

`isolate` stops every unit that is not wanted by the new target — that is why switching to
`multi-user.target` closes your desktop session. To repair a machine that cannot boot, add
`systemd.unit=rescue.target` to the kernel command line at the GRUB menu, or set the default with
`systemctl set-default rescue.target` from a working boot.

:::warning "Do not practise shutdown targets on the lab machine"
`systemctl poweroff`, `reboot`, `halt` and `init 0`/`init 6` really do power off or restart the
machine, and need root. In this lab you will only *read* unit files and parse fixed examples;
never run a shutdown, reboot, `isolate` or `set-default` command, and never edit files under `/etc`
or `/usr/lib/systemd`.
:::

## Comparing the two worlds

| Task | SysV init | systemd |
|---|---|---|
| Configuration | `/etc/inittab`, `/etc/init.d`, `rcN.d` | unit files in `/etc/systemd/system`, `/usr/lib/systemd/system` |
| Default mode | `initdefault` line in `/etc/inittab` | `default.target` symlink |
| Text-mode multi-user | runlevel 3 | `multi-user.target` |
| Graphical desktop | runlevel 5 | `graphical.target` |
| Single-user repair | runlevel 1 / `single` | `rescue.target` (or `emergency.target`) |
| Change mode now | `init 3` | `systemctl isolate multi-user.target` |
| Enable a service | `chkconfig sshd on` / `update-rc.d` | `systemctl enable sshd` |
| Start/stop now | `service ssh start` / `/etc/init.d/ssh start` | `systemctl start ssh` |
| Status | `service ssh status` | `systemctl status ssh` |

:::exam "Exam tip — runlevel questions"
Expect *"List the runlevels and their meaning"*, *"What is the default runlevel in `/etc/inittab` and
how is it set?"* and *"Differentiate SysV init and systemd"*. Write the 0–6 table from memory, then
add a sentence: *"Runlevel 0 halts, 1 is single-user, 3 is multi-user text, 5 is graphical, 6
reboots; systemd expresses the same states as poweroff, rescue, multi-user, graphical and reboot
targets."* If asked where the default is set, say **`id:3:initdefault:` in `/etc/inittab` for SysV**
and **`systemctl set-default` / the `default.target` symlink for systemd** — do not say
`/etc/inittab` on a systemd machine.
:::

:::mistake "Expecting /etc/inittab to exist on Ubuntu or Fedora"
Running `cat /etc/inittab` on a modern system prints `No such file or directory`, and `init 3` may
be a compatibility shim or fail with `Failed to talk to init daemon`. Use `systemctl get-default`,
`systemctl isolate multi-user.target` and `systemctl set-default` instead. The absence of the file
does not mean the system has no default mode — it means systemd stores it as a symlink.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which runlevel is single-user mode, and which number halts the machine?
2. What does the `S20` prefix on `rc3.d/S20ssh` mean?
3. What is the systemd target for runlevel 3? For runlevel 1?
4. Which command shows the default boot target, and which changes it?
5. Why is `/etc/rc.local` discouraged on a systemd machine?
:::
