## Scenario

The lab web server writes an Apache combined access log. A review asks how much traffic was served, which clients dominate and which pages fail. Reading 5,000 lines by eye is not evidence: turn the log into a reproducible report.

## What you are building

`analyze.sh` reads an access log and prints totals, status classes, top clients, top paths and errors. Defaults: input `data/access.log`, top size 5, output stdout. Use shell text tools (`awk`, `sed`, `grep`, `sort`, `uniq`, `head`), not Python, Perl or `jq`; one `awk` pass plus sorted summaries suffices.

## Starter and workspace

From the repository root:

```bash
mkdir -p workspace/capstones/c2-log-analyzer
cp -a capstones/c2-log-analyzer/starter/. workspace/capstones/c2-log-analyzer/
cd workspace/capstones/c2-log-analyzer && chmod +x analyze.sh
cp -a ../../../data/access.log access.log
```

Starter: `analyze.sh` (usage-only skeleton) and `config/report.conf` (defaults). Never edit `data/`.

## Functional requirements

1. Accept `--file FILE` (default `data/access.log`), `--top N` (default 5), `--output FILE` (default stdout) and `--help`.
2. Validate a readable regular input and a positive integer `N`; reject unknown options and missing values.
3. Parse combined format: IP, timestamp, request line, status and bytes; treat `-` bytes as zero, skip malformed lines but count them.
4. Report total requests, unique IPs, bytes, first and last timestamps and a readable time span.
5. Report counts and one-decimal percentages for 2xx, 3xx, 4xx and 5xx based on total requests.
6. Report top `N` client IPs and top `N` paths by count descending, then lexicographically for ties; preserve paths and query strings.
7. Report top `N` 4xx/5xx paths, the 5xx count and the client with the most 4xx responses.
8. Write the report to stdout or `--output` with no extra chatter; quote paths, avoid `eval`, and clean temporary files with a trap.

## CLI, report shape and exit codes

```text
Usage: analyze.sh [--file FILE] [--top N] [--output FILE] [--help]

Access log summary
Total requests: 5000
Unique client IPs: 30
Bytes served: 35438989
First request: 19/Dec/2026:00:00:19 +0000
Last request: 19/Dec/2026:20:17:31 +0000
Time span: 20h 17m 12s

Status breakdown: 2xx  3789  75.8%   (and one line each for 3xx, 4xx, 5xx)

Top 5 client IPs
1. 203.0.113.45  704
Top 5 requested paths
1. /  521
Top 5 error paths
1. /missing  175

Errors
5xx responses: 24
Top 4xx client: 198.51.100.77 (344 responses)
```

Exit `0` on success, `1` for usage errors (unknown option, missing value, non-numeric or zero `N`), `2` for runtime errors (unreadable input, unwritable output). Errors go to stderr.

## Input data

`data/access.log` has 5,000 deterministic combined lines; client IPs come only from 192.0.2.0/24, 198.51.100.0/24 and 203.0.113.0/24. Fixture facts: 5,000 requests, 30 unique IPs, 35,438,989 bytes; statuses 2xx 3789 (75.8%), 3xx 642 (12.8%), 4xx 545 (10.9%), 5xx 24 (0.5%); first `19/Dec/2026:00:00:19 +0000`, last `19/Dec/2026:20:17:31 +0000`; top client `203.0.113.45` (704), top path `/` (521), top error path `/missing` (175), top 4xx client `198.51.100.77` (344).

## Safety rules

- Treat log lines as untrusted data, never shell code; no `eval` or interpolation into commands.
- Read only the input; write only the report inside your workspace.
- Quote paths, use `mktemp` for intermediates, and remove them with a trap.
- Do not edit `data/`. No network access is needed.

## Milestones

1. Parse and validate options; implement `--help`.
2. Validate input and print totals.
3. Add status counts and percentages.
4. Add the three top lists with stable ordering.
5. Add errors, `--output` and path-with-spaces tests.

## Testing plan

```bash
bash -n analyze.sh && shellcheck analyze.sh
./analyze.sh --help
./analyze.sh --file access.log --top 5
./analyze.sh --file access.log --top 3 --output report.txt
./analyze.sh --file access.log --top 0
./analyze.sh --file missing.log
```

Check `report.txt` contains `Total requests: 5000`, `Unique client IPs: 30` and `Bytes served: 35438989`; status lines sum to 5000; top clients start with `203.0.113.45` (704); top paths start with `/` (521); errors show 24 5xx and `198.51.100.77` (344). `--top 0` exits 1; `missing.log` exits 2. Copy the log to `access copy.log`, run with `--file "access copy.log" --output "report copy.txt"`, and confirm identical headline numbers. The default run should take a few seconds.

## Stretch goals

Add `--since`/`--until` date filters, `--json` emitted without `jq`, per-hour counts, or an ASCII bar chart.

## Submission checklist

- [ ] `analyze.sh` is executable, uses `#!/usr/bin/env bash`, and passes `bash -n` and ShellCheck.
- [ ] `--help`, defaults, invalid `--top` and unreadable input behave as specified.
- [ ] Totals, unique IPs, bytes and timestamps match the fixture.
- [ ] Status counts and percentages are correct and sum to 100.0%.
- [ ] Top clients, paths and error paths are correct and stably ordered.
- [ ] The 5xx count and top 4xx client are correct.
- [ ] `--output` writes the same report with no extra chatter.
- [ ] Paths with spaces work, and no fixture number is hard-coded.
- [ ] The script uses shell text tools and finishes in a few seconds.

## How the rubric is applied

Weights total 100: totals and status analysis 30; top lists and error evidence 25; parsing and text-tool craft 20; CLI, validation and exit codes 15; robustness and style 10. Hard-coded fixture numbers earn no correctness credit. Partial credit is given when totals are right but a later section is unstable; unsafe path handling or missing validation loses robustness or CLI marks.
