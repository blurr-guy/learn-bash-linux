#!/usr/bin/env bash
# start.sh — prepare the sandbox and serve Unix & Bash Lab locally.
#
# Usage: ./start.sh [--open | --no-open]
#   PORT=8080 ./start.sh     start looking for a free port at 8080 instead of 8000
#
# On first run this prepares workspace/ automatically. The lab is served at
# http://127.0.0.1:<port>/app/ (localhost only) with the in-browser checker
# enabled, and opened in your browser unless --no-open is given or no desktop
# opener is available.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
HOST="127.0.0.1"
WANT_PORT="${PORT:-8000}"
OPEN_BROWSER=1

for arg in "$@"; do
  case "$arg" in
    --open) OPEN_BROWSER=1 ;;
    --no-open) OPEN_BROWSER=0 ;;
    -h|--help)
      sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "start: unknown option: $arg (try --help)" >&2
      exit 2
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "start: python3 is required but was not found in PATH" >&2
  exit 1
fi
case "$WANT_PORT" in
  ''|*[!0-9]*)
    echo "start: PORT must be a number (got '$WANT_PORT')" >&2
    exit 2
    ;;
esac
if [ ! -f "$ROOT/app/index.html" ] || [ ! -f "$ROOT/app/manifest.js" ]; then
  echo "start: app/ is incomplete (app/index.html or app/manifest.js is missing)" >&2
  echo "       run: bash scripts/build-manifest.sh" >&2
  exit 1
fi

# Create workspace/ on first run, or restore missing sandbox files while keeping
# any answers and terminal results the student already has.
EXPECTED_EX="$(find "$ROOT/exercises" -mindepth 3 -maxdepth 3 -type f -name answer.sh 2>/dev/null | wc -l | tr -d ' ')"
HAVE_EX=0
if [ -d "$ROOT/workspace" ]; then
  HAVE_EX="$(find "$ROOT/workspace" -mindepth 3 -maxdepth 3 -type f -name answer.sh 2>/dev/null | wc -l | tr -d ' ')"
fi
if [ "$EXPECTED_EX" -gt 0 ] && [ "$HAVE_EX" -lt "$EXPECTED_EX" ]; then
  if [ -d "$ROOT/workspace" ]; then
    printf '  setup    refreshing workspace/ (your existing answers are kept)...\n'
  else
    printf '  setup    creating workspace/ for your answers...\n'
  fi
  if ! python3 "$ROOT/scripts/reset_lab.py" --root "$ROOT" --keep-answers >/dev/null; then
    echo "start: could not prepare workspace/ (run ./reset-lab.sh to see why)" >&2
    exit 1
  fi
fi

# Find the first free port at or after WANT_PORT (try 50 of them).
PORT_FOUND="$(python3 - "$WANT_PORT" "$HOST" <<'PY'
import socket
import sys

start, host = int(sys.argv[1]), sys.argv[2]
for port in range(start, start + 50):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try:
            sock.bind((host, port))
        except OSError:
            continue
        print(port)
        break
PY
)"
if [ -z "$PORT_FOUND" ]; then
  echo "start: no free port found between $WANT_PORT and $((WANT_PORT + 49))" >&2
  exit 1
fi
if [ "$PORT_FOUND" != "$WANT_PORT" ]; then
  echo "start: port $WANT_PORT is busy, using $PORT_FOUND instead"
fi

URL="http://$HOST:$PORT_FOUND/app/"
printf '\n  Unix & Bash Lab\n'
printf '  serving  %s\n' "$ROOT"
printf '  open     %s\n' "$URL"
printf '  stop     Ctrl+C\n'
printf '\n'
printf '  Pick a module, open an exercise, write your script and press Run checker.\n'
printf '\n'

if [ "$OPEN_BROWSER" -eq 1 ] && [ -z "${SSH_CONNECTION:-}" ] && [ -z "${NO_BROWSER:-}" ]; then
  if command -v xdg-open >/dev/null 2>&1; then
    (xdg-open "$URL" >/dev/null 2>&1 || true) &
  elif command -v open >/dev/null 2>&1; then
    (open "$URL" >/dev/null 2>&1 || true) &
  elif command -v wslview >/dev/null 2>&1; then
    (wslview "$URL" >/dev/null 2>&1 || true) &
  fi
fi

exec python3 "$ROOT/scripts/serve.py" "$ROOT" "$HOST" "$PORT_FOUND"
