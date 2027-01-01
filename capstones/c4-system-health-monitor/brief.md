## Scenario

A small lab server is monitored by hand: someone logs in, runs `uptime`, glances at memory and disk output, and forgets to check the worker service. Thresholds live in nobody's head, and there is no record of what was seen. A cron-friendly monitor should make the same judgement every time and leave evidence.

You are building `health.sh`, a read-only monitor that evaluates load, memory, uptime, disk capacity and service states against configurable thresholds. It must run against the fake fixture tree `data/health/` for deterministic tests and against live system sources when no fixture root is given.

## What you are building

Write `health.sh`, a Bash program that reads metrics, compares each one with warning and critical thresholds, prints a PASS/WARN/CRIT report, sends alerts to stderr and an optional log, and can emit machine-readable JSON. The default is one run (`--once`), suitable for cron.

The script must not modify system state. Fixture mode reads only the files under `--root`; live mode reads `/proc`, `df -P` and, when available, `systemctl` for the services named in the configuration.

## Starter folder and workspace

From the repository root:

```bash
mkdir -p workspace/capstones/c4-system-health-monitor
cp -a capstones/c4-system-health-monitor/starter/. workspace/capstones/c4-system-health-monitor/
cd workspace/capstones/c4-system-health-monitor
chmod +x health.sh
cp -a ../../../data/health health-fixtures
```

The starter contains `health.sh` (a usage-only skeleton), `config/health.conf` (documented defaults) and `fixtures/README.md` (a pointer to the lab fixture, not a duplicate). Use `health-fixtures/` as the `--root` for every deterministic test.

## Inputs and metrics

With `--root DIR`, the monitor reads this layout:

| Path | Content |
|---|---|
| `proc/loadavg` | One line; first field is the 1-minute load |
| `proc/meminfo` | `MemTotal` and `MemAvailable` in kB |
| `proc/uptime` | Seconds since boot in the first field |
| `disk-usage.txt` | Header plus filesystem, size, used, available, capacity and mount |
| `services.txt` | One service per line: name and state |

Calculate memory used as `(MemTotal - MemAvailable) / MemTotal * 100`, rounded to one decimal. Format uptime as days, hours and minutes. Parse disk capacity as an integer percentage; if the capacity column is missing, compute `used / (used + available) * 100`. Treat any service state other than `online` or `active` as degraded and list it.

Without `--root`, read the live `/proc/loadavg`, `/proc/meminfo` and `/proc/uptime`, run `df -P` for local filesystems, and check each name in `pending_services` with `systemctl is-active` if that command exists. If a live source is unavailable, report it clearly instead of inventing a value.

## Thresholds

The configuration file uses one `key=value` pair per line. Parse it as data; do not `source` it. All numeric keys are required, values must be numbers, and `warn` must be lower than `crit`.

| Key | Default | Meaning |
|---|---:|---|
| `load_warn` | 2.0 | 1-minute load warning |
| `load_crit` | 4.0 | 1-minute load critical |
| `mem_used_warn` | 80 | Memory used percentage warning |
| `mem_used_crit` | 90 | Memory used percentage critical |
| `disk_used_warn` | 80 | Any filesystem capacity warning |
| `disk_used_crit` | 90 | Any filesystem capacity critical |
| `pending_services` | worker | Space- or comma-separated services that must be online |

A metric is PASS below its warning threshold, WARN at or above warning but below critical, and CRIT at or above critical. Any degraded service, including a configured service that is missing or not active, is WARN. The overall result is the worst metric result.

## Functional requirements

1. Accept `--root DIR`, `--config FILE` (default `config/health.conf`), `--json`, `--log FILE`, `--once` and `--help`. Reject unknown options and missing values.
2. Validate the configuration and the root layout before printing a report. Missing files, non-numeric thresholds, `warn >= crit` and an unreadable config are usage/config errors.
3. Read and validate all five fixture inputs. Do not treat a malformed line as zero; report the file and line.
4. Evaluate load, memory and every filesystem independently. Print a section with a PASS, WARN or CRIT label for each metric and the thresholds used.
5. Print uptime as an informational line in days, hours and minutes. Uptime does not affect the exit status.
6. List every service with its state and status; list degraded services explicitly in the alerts.
7. Send one alert line per WARN or CRIT to stderr, each with a timestamp and the measured value. Send nothing to stderr on a fully PASS run.
8. Append a timestamped human-readable report and the alert lines to `--log FILE` when given. Create the log's parent directory only if it already exists; do not create arbitrary directory trees.
9. With `--json`, write valid JSON to stdout and no human report. JSON strings must be escaped; do not use `jq`. Alerts still go to stderr and the log.
10. Exit 0 when everything is PASS, 1 when the worst result is WARN, 2 when it is CRIT, and 3 for usage or configuration errors.
11. Work when the fixture root, config path or log path contains spaces. Quote every expansion and never `eval` file content.
12. Keep fixture mode read-only. Live mode reads system information only and never changes services, thresholds or files outside an explicit `--log`.

## CLI contract

```text
Usage: health.sh [OPTIONS]

  --root DIR     fixture root containing proc/, disk-usage.txt and services.txt
                 (default: live /proc, df -P and systemctl when available)
  --config FILE  threshold file (default: config/health.conf)
  --json         emit JSON only on stdout
  --log FILE     append a timestamped report and alerts to FILE
  --once         run one check and exit (default)
  -h, --help     show help and exit
```

| Exit | Meaning |
|---:|---|
| 0 | Every metric is PASS |
| 1 | At least one WARN and no CRIT |
| 2 | At least one CRIT |
| 3 | Usage error, invalid config or unreadable fixture |

## Report and JSON shape

The human report must contain the overall result and one labelled line per metric:

```text
Health report
Root: health-fixtures
Overall: WARN

Load
  load1 0.42  PASS  (warn 2.0, crit 4.0)

Memory
  used 65.0%  PASS  (warn 80%, crit 90%)

Uptime
  5d 0h 1m  INFO

Disk
  /  85%  WARN  (warn 80%, crit 90%)
  /data  62%  PASS
  /run  5%  PASS

Services
  nginx  online  PASS
  worker  degraded  WARN
```

A JSON run must produce one object with at least these keys: `timestamp`, `root`, `overall`, `exit_code`, `metrics` (with `load1`, `load_status`, `memory_used_percent`, `memory_status`, `uptime_seconds`, `uptime_human`, `disks`, `services`) and `alerts`. `disks` is an array of objects with `filesystem`, `mount`, `used_percent` and `status`; `services` is an array with `name`, `state` and `status`.

## Fixture expectations

`data/health/` is deterministic fake data:

| Metric | Value | Status with default thresholds |
|---|---:|---|
| Load1 | 0.42 | PASS |
| Memory used | 65.0% | PASS |
| Uptime | 432100 seconds (5d 0h 1m) | INFO |
| `/` | 85% | WARN |
| `/data` | 62% | PASS |
| `/run` | 5% | PASS |
| `worker` | degraded | WARN |

The overall result is WARN and the exit status is 1. All addresses and hostnames in the fixture are fake.

## Safety rules

- Fixture mode is read-only. Do not write into `data/` or the fixture root.
- Write only to an explicit `--log` path inside your workspace.
- Never run service-changing commands, `kill`, `systemctl start`, `mount` or package managers.
- Do not `source` the config; parse key=value lines so a config file cannot execute code.
- Quote paths and values. Test a root path and a log path containing spaces.
- Do not use `eval`, do not parse `ls`, and do not trust fixture text as shell syntax.
- Keep the JSON emitter deterministic and escape quotes, backslashes and control characters.

## Milestones

1. Parse options, validate them and implement `--help`.
2. Parse and validate the config without `source`.
3. Read the fixture files and validate their shape.
4. Compute load, memory, uptime and disk results.
5. Add service states and the overall status.
6. Add stderr alerts, `--log` and `--json`.
7. Add live mode and verify it degrades gracefully when a source is unavailable.
8. Run the fixture tests, the OK/WARN/CRIT cases and the space-in-path case.

## Testing plan

```bash
bash -n health.sh
shellcheck health.sh
./health.sh --help
./health.sh --root health-fixtures --config config/health.conf
echo "exit=$?"
./health.sh --root health-fixtures --json
./health.sh --root health-fixtures --log health.log
./health.sh --root missing-root
./health.sh --root health-fixtures --config config/health-bad.conf
```

Expected checks:

- The default fixture run reports load `0.42 PASS`, memory `65.0% PASS`, uptime `5d 0h 1m`, disk `/ 85% WARN`, `/data 62% PASS`, `/run 5% PASS`, and `worker degraded WARN`.
- The overall result is WARN and `echo "exit=$?"` prints `exit=1`.
- The WARN alerts on stderr mention the root filesystem and the worker service.
- `--json` prints one valid JSON object; parse it with an available JSON tool in your test, not from inside `health.sh`.
- `health.log` contains a timestamped report and the same alert lines.

Create an all-PASS fixture and a CRIT config in your workspace:

```bash
cp -a health-fixtures health-ok
sed -i 's/^worker degraded$/worker online/' health-ok/services.txt
./health.sh --root health-ok --config config/health.conf
echo "exit=$?"

sed -e 's/^mem_used_warn=.*/mem_used_warn=50/' \
    -e 's/^mem_used_crit=.*/mem_used_crit=60/' \
    config/health.conf > config/health-crit.conf
./health.sh --root health-fixtures --config config/health-crit.conf
echo "exit=$?"
```

The first should exit 0; the second should report CRIT for memory and exit 2. A missing root, a config with `load_warn=abc`, and a config with `load_warn=5` and `load_crit=4` must all exit 3. Copy the fixture to `health fixtures` and confirm `--root "health fixtures" --log "health log.txt"` works.

## Stretch goals

- Add `--interval SECONDS` for a foreground loop while keeping `--once` the default.
- Add per-filesystem ignore patterns such as `tmpfs`.
- Add a `--quiet` mode that prints only alerts.
- Add a `--state FILE` to remember the previous result and report changes.

## Submission checklist

- [ ] `health.sh` is executable, uses `#!/usr/bin/env bash` and passes `bash -n`.
- [ ] ShellCheck reports no warnings.
- [ ] `--help` documents every option and exit code.
- [ ] Config parsing validates numbers, `warn < crit` and required keys without `source`.
- [ ] Fixture mode validates all five inputs and fails clearly on a missing file.
- [ ] Load, memory and every disk row get the correct PASS/WARN/CRIT label.
- [ ] Uptime is formatted as days, hours and minutes.
- [ ] Degraded services are listed, and configured `pending_services` are checked.
- [ ] WARN and CRIT alerts go to stderr with timestamps; a PASS run is quiet.
- [ ] `--log` appends a timestamped report and alerts.
- [ ] `--json` emits valid escaped JSON only on stdout.
- [ ] Fixture, OK, WARN, CRIT and usage/config exit codes are demonstrated.
- [ ] Paths containing spaces work for `--root`, `--config` and `--log`.

## How the rubric is applied

| Criterion | Weight | Full marks |
|---|---:|---|
| Metric correctness | 25 | Load, memory percentage, uptime, every disk row and every service state are read and computed correctly |
| Threshold classification | 20 | PASS/WARN/CRIT boundaries, overall status and exit codes 0/1/2 are exact |
| Alerts, log and JSON | 20 | Timestamped stderr alerts, append-only log and valid escaped JSON with the required keys |
| CLI, config and fixture validation | 15 | Options, help, config parsing, root validation and exit 3 errors are complete and clear |
| Robustness and style | 10 | Quoting, spaces, read-only behaviour, ShellCheck-clean code and no `eval` or `source` of config |
| Live mode and cron readiness | 10 | Live `/proc`/`df` sources work, unavailable tools degrade gracefully, and one-shot operation is documented |

A monitor that invents a value for a missing file, changes system state, or returns 0 while reporting WARN fails the corresponding criterion. Partial credit is available for correct fixture metrics with incomplete JSON or live-mode handling.
