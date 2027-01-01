:::why "free tells you memory pressure; uptime tells you CPU pressure"

**`free -m`** shows memory in MiB. The `available` column estimates how much can be given to new applications without swapping; `used` is total minus free minus buffers/cache in older output. **Swap** is disk-backed overflow: lots of swap-in/out means memory pressure and slow performance.

```transcript
$ printf '              total        used        free      shared  buff/cache   available\nMem:           3936        1200         800         100        1936        2500\nSwap:          2047           0        2047\n' > free.txt
$ awk '$1 == "Mem:" { printf "mem-used=%.0f%% available=%s\n", 100*$3/$2, $7 }' free.txt
mem-used=30% available=2500
$ awk '$1 == "Mem:" { t=$2; u=$3 } $1 == "Swap:" { printf "swap=%s/%s\n", $3, $2 }' free.txt
swap=0/2047
```

- `free -h` uses human units; `-s 2` refreshes every 2 seconds; `-w` splits buffers and cache.
- `vmstat 1 5` shows runnable processes, swap and CPU every second; `top` and `htop` give live per-process views.
- **Page cache** uses free memory for file data; Linux reports it as buff/cache, so "free" being low is normal. Look at `available` and swap activity instead.
- **Out of memory:** the kernel OOM killer terminates a process when memory and swap are exhausted; `dmesg` logs it (may need privileges).
:::
