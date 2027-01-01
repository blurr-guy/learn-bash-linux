#!/usr/bin/env bash
# run_check.sh — run one exercise checker against an answer file in a fresh scratch directory.
#
# Usage: scripts/lib/run_check.sh <module/exNN> <answer-file> [--record] [--keep] [--timeout SECONDS]
#
# This is the engine behind ./check. tests/run-all.sh calls it directly with reference and
# broken answers so it never has to touch the student's workspace.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

usage() {
  cat <<'EOF'
Usage: scripts/lib/run_check.sh <module/exNN> <answer-file> [--record] [--keep] [--timeout SECONDS]
EOF
}

die() {
  echo "check: $*" >&2
  exit 2
}

if [ "$#" -lt 2 ]; then
  usage >&2
  exit 2
fi

id="$1"
answer_input="$2"
shift 2

record=0
keep=0
timeout_secs="${CHECK_TIMEOUT:-15}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --record) record=1 ;;
    --keep) keep=1 ;;
    --timeout)
      [ "$#" -ge 2 ] || die "--timeout needs a value"
      timeout_secs="$2"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *) die "unknown option: $1" ;;
  esac
  shift
done

case "$id" in
  */*) ;;
  *) die "exercise id must look like 07-pipes-and-filters/ex03 (got '$id')" ;;
esac
module="${id%%/*}"
ex="${id#*/}"
[ "$module" != "$id" ] || die "exercise id must look like 07-pipes-and-filters/ex03 (got '$id')"

exdir="$ROOT/exercises/$module/$ex"
[ -f "$exdir/exercise.json" ] || die "unknown exercise '$id' (no such file: exercises/$id/exercise.json)"
[ -f "$exdir/check.sh" ] || die "exercise '$id' has no check.sh"
[ -f "$answer_input" ] || die "answer file not found: $answer_input (run ./reset-lab.sh to create your sandbox)"
command -v python3 >/dev/null 2>&1 || die "python3 is required but was not found in PATH"

mkdir -p "$ROOT/workspace/.check"
base="$(mktemp -d "$ROOT/workspace/.check/${module}__${ex}__XXXXXX")" || die "could not create a scratch directory under workspace/.check"
scratch="$base/run"
meta="$base/meta"
mkdir -p "$scratch" "$meta"

cleanup() {
  if [ "$keep" -eq 1 ]; then
    echo "check: kept scratch directory: $base"
  else
    rm -rf "$base"
  fi
}
trap cleanup EXIT

# Copy the answer and the pristine fixtures into the scratch directory.
cp "$answer_input" "$scratch/answer.sh" || die "could not copy answer file"
while IFS= read -r fixture; do
  [ -n "$fixture" ] || continue
  src="$ROOT/data/$fixture"
  if [ ! -e "$src" ]; then
    die "fixture 'data/$fixture' required by $id is missing (run scripts/generate-data.sh)"
  fi
  mkdir -p "$(dirname "$scratch/$fixture")"
  cp -R "$src" "$scratch/$fixture" || die "could not copy fixture data/$fixture"
done < <(python3 -c 'import json, sys
ex = json.load(open(sys.argv[1], encoding="utf-8"))
for item in ex.get("fixtures", []):
    print(item)' "$exdir/exercise.json")

title="$(python3 -c 'import json, sys
print(json.load(open(sys.argv[1], encoding="utf-8")).get("title", ""))' "$exdir/exercise.json")"

printf '== %s · %s ==\n' "$id" "$title"

status=0
CHECK_ID="$id" \
CHECK_MODULE="$module" \
CHECK_EX="$ex" \
CHECK_ANSWER="$scratch/answer.sh" \
CHECK_SCRATCH="$scratch" \
CHECK_META="$meta" \
CHECK_REPO="$ROOT" \
CHECK_EXPECTED="$ROOT/expected/$module/$ex.out" \
CHECK_TIMEOUT="$timeout_secs" \
CHECK_RESULT_FILE="$meta/result" \
  bash "$exdir/check.sh" </dev/null || status=$?

passed=0
failed=0
if [ -f "$meta/result" ]; then
  read -r passed failed <"$meta/result" || true
else
  printf '  [FAIL] checker did not finish (crashed with status %s)\n' "$status"
  failed=1
fi

total=$((passed + failed))
if [ "$status" -eq 0 ] && [ "$failed" -eq 0 ] && [ "$passed" -gt 0 ]; then
  state="pass"
  printf '%s\n' "----------------------------------------------------------------------"
  printf 'PASS  %s  (%s/%s checks)\n' "$id" "$passed" "$total"
else
  state="fail"
  printf '%s\n' "----------------------------------------------------------------------"
  printf 'FAIL  %s  (%s/%s checks)\n' "$id" "$passed" "$total"
fi

if [ "$record" -eq 1 ]; then
  python3 "$ROOT/scripts/record_result.py" "$ROOT/workspace/.lab-results.json" "$id" "$state" "$passed" "$total" \
    || echo "check: warning: could not record the result in workspace/.lab-results.json" >&2
fi

[ "$state" = "pass" ]
