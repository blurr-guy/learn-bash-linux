:::why "When a server does not come back after a reboot, you need a map"
A machine that will not boot gives you almost no feedback: a blank screen, a blinking cursor, or one
cryptic line. Knowing the *stages* it passes through — firmware, bootloader, kernel, initramfs,
init — tells you where to look and which log will explain the failure. The same sequence explains
why a kernel upgrade asks you to reboot and why a broken `/etc/fstab` drops you into an emergency
prompt.
:::

## The five stages in one picture

Every modern Linux boot follows the same hand-off, even though the names and details vary by
distribution:

```text
 power on
    │
    ▼
[1] Firmware        BIOS or UEFI: POST, find a bootable disk
    │
    ▼
[2] Bootloader      GRUB (or systemd-boot): show menu, load kernel + initramfs
    │
    ▼
[3] Kernel          decompress, probe hardware, mount root filesystem
    │
    ▼
[4] initramfs       tiny temporary root with drivers needed to reach the real root
    │
    ▼
[5] init            PID 1: SysV init or systemd, starts services and the login prompt
```

The three stages students most often mix up are **bootloader**, **kernel** and **init**. Keep their
jobs separate:

| Stage | Program (typical) | Job | Lives on disk as |
|---|---|---|---|
| Firmware | BIOS or UEFI | Test hardware (POST), choose a boot device, load the first stage | ROM/flash on the motherboard |
| Bootloader | GRUB 2 | Present a menu, load the kernel and initramfs into memory, pass a command line | `/boot/grub/grub.cfg` (generated) |
| Kernel | `vmlinuz-…` | Initialise CPU, memory, drivers; mount the root filesystem; start the first user-space process | `/boot/vmlinuz-…` |
| initramfs | temporary root | Load the drivers and scripts needed to find and mount the *real* root (LVM, RAID, encryption, NFS) | `/boot/initrd.img-…` |
| init | SysV `init` or `systemd` | Become PID 1 and start everything else: services, getty, display manager | `/sbin/init` (often a link to systemd) |

:::story "Why is initramfs even needed?"
The kernel has drivers built in or as modules, but modules sit on the root filesystem — and the
kernel cannot mount the root filesystem until it has the driver for the disk controller, LVM or
encryption. The **initial RAM filesystem** breaks the circle: the bootloader loads a small archive
into RAM together with the kernel; the kernel unpacks it as a temporary root, loads the handful of
modules it needs, mounts the real root, and then hands over to the real `/sbin/init`. Once boot is
finished the initramfs is discarded.
:::

## Stage 1 — BIOS and UEFI

**BIOS** (*Basic Input/Output System*) is the older firmware interface. After a power-on self-test
it reads the first sector of a boot disk (the MBR) and jumps to the bootloader code stored there.
BIOS is tied to 16-bit real mode and to MBR partitioning (disks up to 2 TiB, four primary
partitions).

**UEFI** (*Unified Extensible Firmware Interface*) is the modern replacement. It understands GPT
partitioning and FAT filesystems, and it boots an **EFI executable** stored on an **EFI System
Partition** (ESP), usually mounted at `/boot/efi`. UEFI is what makes Secure Boot and firmware
boot entries such as `ubuntu` in `efibootmgr` possible.

You meet the firmware in everyday work through:

- the boot-device order in the firmware setup screen (often `F2`, `F10` or `Del` at power-on);
- the **EFI System Partition** listed by `lsblk -f` or `fdisk -l`;
- **Secure Boot**, which refuses to load kernels or bootloaders whose signature it does not trust.

## Stage 2 — GRUB, the bootloader

**GRUB** (GRand Unified Bootloader, version 2) is the default bootloader on most Linux
distributions. Its job is small but critical:

1. show a menu of operating systems and kernel versions (hidden by default unless another OS is
   installed or you hold `Shift`/`Esc`);
2. load the chosen kernel image and its initramfs into memory;
3. pass a **kernel command line** — options such as the root device, read-only or quiet boot.

GRUB's configuration is generated. On Debian/Ubuntu the main file is `/boot/grub/grub.cfg`; on
RHEL/Fedora it is `/boot/grub2/grub.cfg`. You should **not edit that file by hand**, because
`update-grub` or `grub2-mkconfig` overwrites it. Instead you edit the small files under
`/etc/default/grub` and `/etc/grub.d/` and regenerate.

```transcript
$ printf 'menuentry "Ubuntu" {\n    linux /vmlinuz root=/dev/sda2 ro\n    initrd /initrd.img\n}\n' > grub.cfg
$ grep -E '^[[:space:]]+(linux|initrd)' grub.cfg
    linux /vmlinuz root=/dev/sda2 ro
    initrd /initrd.img
```

The lines inside a `menuentry` show the hand-off exactly: `linux` loads the kernel with its command
line, `initrd` loads the initial RAM filesystem.

The kernel command line is visible while the machine runs in `/proc/cmdline`. It is a single line
of `key=value` words plus bare flags:

```transcript
$ printf 'BOOT_IMAGE=/vmlinuz-6.8.0-lab root=/dev/mapper/vg-root ro quiet splash\n' > cmdline.txt
$ tr ' ' '\n' < cmdline.txt | grep -E '^(root=|ro$)'
root=/dev/mapper/vg-root
ro
```

Here `root=/dev/mapper/vg-root` tells the kernel which block device holds the real root filesystem,
`ro` mounts it read-only at first (so `fsck` can run safely), and `quiet splash` only control how
much is printed during boot. If you ever need the verbose boot messages, remove `quiet` from
`GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub` and regenerate the config.

:::note "The boot menu is a rescue tool"
At the GRUB menu you can press `e` to edit a menu entry for one boot only. Adding
`systemd.unit=rescue.target`, `single` or `rd.break` is the standard way to recover a machine whose
root password is forgotten or whose boot hangs. Nothing is saved unless you edit the config files
afterwards.
:::

## Stage 3 — the kernel and initramfs

Once GRUB jumps into the kernel, the kernel:

- decompresses itself and sets up CPU, memory management and interrupts;
- probes buses and loads built-in drivers;
- reads the command line (`root=`, `ro`/`rw`, `quiet`);
- mounts the **initramfs** as a temporary root filesystem;
- runs `/init` from that initramfs.

The initramfs contains just enough to mount the *real* root: storage drivers (`nvme`, `virtio`,
`ahci`), device-mapper for LVM, `cryptsetup` for encrypted disks, and scripts that assemble them.
When it succeeds it mounts the real root and switches to it with `switch_root`, then executes
`/sbin/init`.

The kernel is not a process you can kill; it is the environment every process runs in. Its messages
are kept in a ring buffer and can be read with `dmesg` (module 15 covers it). Missing firmware or a
disk controller the initramfs does not know about appears here as a timeout or as
`Unable to find a medium containing a live file system`.

## Stage 4 — init becomes PID 1

After the switch, the first ordinary process runs: **`init`**. On classic UNIX systems `init` was
a small program (SysV init) that read `/etc/inittab`; on modern systems it is **systemd**, though
the executable is still called `/sbin/init`. PID 1 has special duties:

- it is the ancestor of every other process (orphans are re-parented to it);
- it adopts and reaps zombie processes;
- it starts, stops and supervises services;
- it brings the system to the requested **runlevel** (SysV) or **target** (systemd);
- when PID 1 exits, the kernel panics or powers off.

Section 02 explains how SysV and systemd each decide *what* to start; section 03 shows how systemd
units describe individual services.

## Putting the stages in order

```transcript
$ printf 'firmware\nbootloader\nkernel\ninitramfs\ninit\n' > boot-order.txt
$ awk '{ print NR ". " $0 }' boot-order.txt
1. firmware
2. bootloader
3. kernel
4. initramfs
5. init
```

:::exam "Exam tip — the boot sequence question"
A very common exam question is *"Explain the Linux boot process"* or *"Arrange the stages in
order"*. Answer with the five stages **and one clause of purpose each**: firmware (POST, finds boot
device), bootloader like GRUB (loads kernel and initramfs, passes command line), kernel
(initialises hardware, mounts initramfs), initramfs (loads drivers and mounts the real root), init
or systemd as PID 1 (starts services and login). Mention the kernel command line (`root=`) and
`/sbin/init` if you want full marks. Do not say the kernel "starts the services" — PID 1 does.
:::

:::mistake "Editing /boot/grub/grub.cfg directly"
After a kernel update your change disappears: installing a new kernel triggers `update-grub` (or
`grub2-mkconfig`), which rebuilds `grub.cfg` from `/etc/default/grub` and `/etc/grub.d/`. Edit those
sources and regenerate. Similarly, a syntax error in a hand-edited `grub.cfg` can make the machine
unbootable, so keep a rescue USB or a second kernel entry.
:::

:::mistake "Thinking the kernel is the whole operating system"
The kernel alone cannot give you a shell. It mounts filesystems and starts one program, `/sbin/init`;
everything a user recognises — prompt, commands, login — comes from user-space programs started by
init. That is why "Linux" strictly means the kernel, while "GNU/Linux" or a distribution means
kernel plus user space.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. List the five boot stages in order.
2. What two files does GRUB load before the kernel starts running?
3. Why is an initramfs needed when the root filesystem is on LVM or encrypted?
4. Which process is PID 1 on a systemd machine, and what is its executable called?
5. Name one difference between BIOS and UEFI.
:::
