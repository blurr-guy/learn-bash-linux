#!/usr/bin/env bash
# setup-check.sh — check that this machine has everything Unix & Bash Lab needs.
#
# Exit status: 0 if every required tool is present, 1 otherwise.
# Optional tools (shellcheck, gdb, at, ...) never cause a failure; the script only
# tells you what you would gain by installing them.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
missing_required=0
missing_optional=0
optional_missing_names=()

version_of() {
  # Print the first line of a tool's --version output (never fails the script).
  local name="$1" line=""
  case "$name" in
    awk)
      line="$(awk --version 2>/dev/null | head -n 1)" || true
      [ -n "$line" ] || line="$(awk -W version 2>&1 | head -n 1)" || true
      ;;
    make)
      line="$(make --version 2>/dev/null | head -n 1)" || true
      ;;
    *)
      line="$("$name" --version 2>/dev/null | head -n 1)" || true
      ;;
  esac
  printf '%s' "${line:0:72}"
}

check_tool() {
  local name="$1" required="$2"
  if command -v "$name" >/dev/null 2>&1; then
    printf '  [ ok ]      %-12s %s\n' "$name" "$(version_of "$name")"
  elif [ "$required" = 1 ]; then
    printf '  [ MISSING ] %-12s required\n' "$name"
    missing_required=$((missing_required + 1))
  else
    printf '  [ absent ]  %-12s optional\n' "$name"
    missing_optional=$((missing_optional + 1))
    optional_missing_names+=("$name")
  fi
}

echo "Unix & Bash Lab — setup check"
echo

# ---- bash and python need real version checks -----------------------------
echo "Core:"
if command -v bash >/dev/null 2>&1; then
  bash_major="$(bash -c 'printf "%s" "${BASH_VERSINFO[0]}"')"
  bash_ver="$(bash -c 'printf "%s.%s.%s" "${BASH_VERSINFO[0]}" "${BASH_VERSINFO[1]}" "${BASH_VERSINFO[2]}"')"
  if [ "${bash_major:-0}" -ge 4 ]; then
    printf '  [ ok ]      %-12s %s\n' "bash" "$bash_ver (4.0 or newer required)"
  else
    printf '  [ TOO OLD ] %-12s %s (4.0 or newer required; macOS ships 3.2 — brew install bash)\n' "bash" "$bash_ver"
    missing_required=$((missing_required + 1))
  fi
else
  printf '  [ MISSING ] %-12s required\n' "bash"
  missing_required=$((missing_required + 1))
fi
if command -v python3 >/dev/null 2>&1; then
  py_ver="$(python3 -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])' 2>/dev/null || echo "unknown")"
  if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' 2>/dev/null; then
    printf '  [ ok ]      %-12s %s (3.10 or newer required)\n' "python3" "$py_ver"
  else
    printf '  [ TOO OLD ] %-12s %s (3.10 or newer required)\n' "python3" "$py_ver"
    missing_required=$((missing_required + 1))
  fi
else
  printf '  [ MISSING ] %-12s required\n' "python3"
  missing_required=$((missing_required + 1))
fi
echo

echo "Required command-line tools (used in lessons and exercises):"
for tool in awk sed grep sort uniq cut tr find xargs jq diff comm file stat tar gzip zip unzip curl rsync perl gcc make; do
  check_tool "$tool" 1
done
echo

echo "Optional tools (the lab works without them; checks degrade gracefully):"
check_tool shellcheck 0
check_tool cal 0
check_tool info 0
check_tool gdb 0
check_tool at 0
check_tool vim 0
check_tool tree 0
check_tool column 0
check_tool bzip2 0
check_tool xz 0
check_tool dig 0
check_tool ss 0
check_tool nc 0
echo

echo "This copy of the lab:"
for rel in "check" "start.sh" "reset-lab.sh" "app/index.html" "app/manifest.js" "data/access.log"; do
  if [ -e "$ROOT/$rel" ]; then
    printf '  [ ok ]      %s\n' "$rel"
  else
    printf '  [ absent ]  %s\n' "$rel"
    if [ "$rel" = "data/access.log" ]; then
      echo "              run: bash scripts/generate-data.sh"
    elif [ "$rel" = "app/manifest.js" ]; then
      echo "              run: bash scripts/build-manifest.sh"
    fi
  fi
done
if [ -d "$ROOT/workspace" ]; then
  printf '  [ ok ]      %s\n' "workspace/ (sandbox exists)"
else
  printf '  [ absent ]  %s\n' "workspace/ — run ./reset-lab.sh to create your sandbox"
fi
echo

if [ "$missing_required" -gt 0 ]; then
  echo "Result: $missing_required required item(s) missing or too old."
  echo "  Debian/Ubuntu: sudo apt install bash python3 jq gawk sed grep findutils tar gzip zip unzip curl rsync perl gcc make"
  echo "  Fedora:        sudo dnf install bash python3 jq gawk sed grep findutils tar gzip zip unzip curl rsync perl gcc make"
  echo "  macOS:         brew install bash python jq gawk gnu-sed grep findutils gnu-tar gzip zip curl rsync perl gcc make"
  exit 1
fi

echo "Result: all required tools are present."
if [ "$missing_optional" -gt 0 ]; then
  echo "Optional tools not installed: ${optional_missing_names[*]}"
  echo "  shellcheck → lint your scripts (module 29):  sudo apt install shellcheck  |  brew install shellcheck"
  echo "  cal        → printed calendars (module 01, optional):  sudo apt install bsdmainutils util-linux  |  brew install util-linux"
  echo "  info       → GNU info manuals (module 01, optional):  sudo apt install info  |  brew install texinfo"
  echo "  gdb        → step through C programs (module 37):  sudo apt install gdb  |  brew install gdb"
  echo "  at         → one-shot job scheduling (module 17):  sudo apt install at  |  brew install at"
fi
exit 0
