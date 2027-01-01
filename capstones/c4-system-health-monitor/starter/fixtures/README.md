# Fixture root for Capstone C4

The deterministic fixture is already in the lab at `data/health/`. Do not copy
it into this starter folder; copy it into your workspace when you begin:

```bash
cp -a ../../../data/health health-fixtures
```

The fixture root has this layout:

```text
health-fixtures/
  proc/loadavg
  proc/meminfo
  proc/uptime
  disk-usage.txt
  services.txt
```

Run the monitor with `--root health-fixtures` for repeatable results. Without
`--root`, the finished script reads live `/proc`, `df -P` and, when available,
`systemctl` for the services named in `config/health.conf`.
