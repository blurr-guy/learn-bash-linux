#!/usr/bin/env bash
# health.sh — starter skeleton for Capstone C4, "System Health Monitor with Threshold Alerts".
#
# This file is intentionally a usage screen only. Read brief.md, then add
# config parsing, fixture and live metric readers, threshold classification,
# alerts, logging and JSON output. Keep the finished script read-only.
#
# Run it with --help to see the contract you are implementing.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: health.sh [OPTIONS]

Read load, memory, uptime, disk and service metrics, compare them with
thresholds, and report PASS, WARN or CRIT for each metric.

Options:
  --root DIR     fixture root containing proc/, disk-usage.txt and services.txt
                 (default: live /proc, df -P and systemctl when available)
  --config FILE  threshold file (default: config/health.conf)
  --json         emit JSON only on stdout
  --log FILE     append a timestamped report and alerts to FILE
  --once         run one check and exit (default)
  -h, --help     show this help and exit

Exit status:
  0  every metric is PASS
  1  at least one WARN and no CRIT
  2  at least one CRIT
  3  usage error, invalid config or unreadable fixture
EOF
}

main() {
  case "${1:-}" in
    -h|--help)
      usage
      ;;
    "")
      printf 'health.sh: no options supplied; try --help\n' >&2
      usage >&2
      return 3
      ;;
    *)
      printf 'health.sh: starter skeleton only handles --help (received: %s)\n' "$1" >&2
      usage >&2
      return 3
      ;;
  esac
}

main "$@"
