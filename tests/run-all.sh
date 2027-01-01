#!/usr/bin/env bash
# tests/run-all.sh — the lab's self-test suite.
#
# Verifies that:
#   * data/ is reproduced byte-for-byte by scripts/generate-data.sh
#   * generated app/manifest.js, app/search-index.js and docs/CURRICULUM.md are up to date
#   * scripts/validate_lab.py passes (required files, JSON, placeholders, links, structure)
#   * the web app's JavaScript parses (when node is available)
#   * every shell script is ShellCheck-clean (skipped when shellcheck is not installed)
#   * every lesson transcript block matches its documented output
#   * every exercise's reference solution passes and empty / wrong answers fail
#   * ./check --list works and reset_lab.py obeys its safety contract
#
# Usage: ./tests/run-all.sh
# Exit status: 0 if nothing failed (skips do not fail the run), 1 otherwise.
#
# This suite never records results into workspace/.lab-results.json and never touches
# workspace/<module>/<exercise>/answer.sh files.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT" || exit 1
export PYTHONDONTWRITEBYTECODE=1

TMP_TEST="$(mktemp -d "${TMPDIR:-/tmp}/unixbashlab-tests.XXXXXX")" || { echo "tests: could not create a temp directory" >&2; exit 1; }
WORKSPACE_EXISTED=0
[ -d "$ROOT/workspace" ] && WORKSPACE_EXISTED=1

# shellcheck disable=SC2329  # invoked indirectly by the EXIT trap
cleanup() {
  rm -rf "$TMP_TEST"
  # run_check.sh creates workspace/.check; remove only empty directories we may have caused.
  if [ "$WORKSPACE_EXISTED" -eq 0 ]; then
    rmdir "$ROOT/workspace/.check" 2>/dev/null || true
    rmdir "$ROOT/workspace" 2>/dev/null || true
  fi
}
trap cleanup EXIT

passed=0
failed=0
skipped=0

ok()   { passed=$((passed + 1));  printf '  [ok]   %s\n' "$*"; }
bad()  { failed=$((failed + 1));  printf '  [FAIL] %s\n' "$*"; }
skip() { skipped=$((skipped + 1)); printf '  [skip] %s\n' "$*"; }
section() { printf '\n== %s ==\n' "$*"; }
indent() { sed 's/^/         /'; }
checks_part() {
  local s="$1"
  s="${s##*\(}"
  printf '%s' "${s%)}"
}

printf 'Unix & Bash Lab — self-test\n'

# ---------------------------------------------------------------- 1. fixtures
section "Deterministic fixture data"
out="$(bash scripts/generate-data.sh --out "$TMP_TEST/data-check" 2>&1)"
rc=$?
if [ "$rc" -ne 0 ]; then
  bad "scripts/generate-data.sh failed (exit $rc)"
  printf '%s\n' "$out" | indent
elif diff -rq data "$TMP_TEST/data-check" >"$TMP_TEST/data.diff" 2>&1; then
  ok "scripts/generate-data.sh reproduces data/ byte-for-byte (diff -r clean)"
else
  bad "data/ differs from a fresh generation:"
  sed -n '1,8p' "$TMP_TEST/data.diff" | indent
fi

# ---------------------------------------------------------------- 2. manifest
section "Manifest and generated files"
out="$(bash scripts/build-manifest.sh --check 2>&1)"
rc=$?
if [ "$rc" -eq 0 ]; then
  ok "app/manifest.js, app/search-index.js and docs/CURRICULUM.md are up to date"
else
  bad "generated files are stale or the manifest is invalid:"
  printf '%s\n' "$out" | sed -n '1,20p' | indent
fi

# ---------------------------------------------------------------- 3. validation
section "Static validation (files, JSON, placeholders, links, structure, leaks)"
out="$(python3 scripts/validate_lab.py 2>&1)"
rc=$?
if [ "$rc" -eq 0 ]; then
  ok "$(printf '%s\n' "$out" | tail -n 1)"
else
  bad "scripts/validate_lab.py reported problems:"
  printf '%s\n' "$out" | indent
fi

# ---------------------------------------------------------------- 4. app syntax
section "Web app JavaScript syntax"
if command -v node >/dev/null 2>&1; then
  js_problems=0
  js_checked=0
  for f in app/js/*.js; do
    js_checked=$((js_checked + 1))
    if ! node --input-type=module --check <"$f" >/dev/null 2>"$TMP_TEST/js.err"; then
      js_problems=$((js_problems + 1))
      bad "syntax error in $f:"
      sed -n '1,6p' "$TMP_TEST/js.err" | indent
    fi
  done
  for f in app/manifest.js app/search-index.js; do
    [ -f "$f" ] || continue
    js_checked=$((js_checked + 1))
    if ! node --check "$f" >/dev/null 2>"$TMP_TEST/js.err"; then
      js_problems=$((js_problems + 1))
      bad "syntax error in $f:"
      sed -n '1,6p' "$TMP_TEST/js.err" | indent
    fi
  done
  if [ "$js_problems" -eq 0 ]; then
    ok "$js_checked JavaScript files parse cleanly (node $(node --version))"
  fi
else
  skip "node not found — JavaScript syntax check skipped"
fi

# ---------------------------------------------------------------- 5. shellcheck
section "ShellCheck"
if command -v shellcheck >/dev/null 2>&1; then
  sh_files=()
  while IFS= read -r f; do
    [ -n "$f" ] && sh_files+=("$f")
  done < <(
    for f in check start.sh setup-check.sh reset-lab.sh scripts/*.sh scripts/lib/*.sh tests/*.sh; do
      [ -f "$f" ] && printf '%s\n' "$f"
    done
    find exercises -type f -name '*.sh' | sort
  )
  out="$(shellcheck -x "${sh_files[@]}" 2>&1)"
  rc=$?
  if [ "$rc" -eq 0 ]; then
    ok "ShellCheck is clean on ${#sh_files[@]} scripts (version $(shellcheck --version | awk '/^version:/ {print $2}'))"
  else
    bad "ShellCheck reported problems:"
    printf '%s\n' "$out" | sed -n '1,50p' | indent
  fi
else
  skip "ShellCheck not installed — lint step skipped (install: sudo apt install shellcheck | brew install shellcheck)"
fi

# ---------------------------------------------------------------- 6. transcripts
section "Lesson transcript examples"
out="$(python3 tests/verify_lesson_examples.py 2>&1)"
rc=$?
if [ "$rc" -eq 0 ]; then
  summary_line="$(printf '%s\n' "$out" | grep '^lessons: .* verified' | tail -n 1)"
  ok "${summary_line:-lesson transcripts matched}"
else
  bad "lesson transcript verification failed:"
  printf '%s\n' "$out" | tail -n 40 | indent
fi

# ---------------------------------------------------------------- 7. exercises
section "Exercises: reference solutions pass, empty and wrong answers fail"
printf '#!/usr/bin/env bash\necho "this answer is deliberately wrong"\nexit 0\n' >"$TMP_TEST/wrong.sh"
: >"$TMP_TEST/empty.sh"
ex_count=0
while IFS= read -r id; do
  ex_count=$((ex_count + 1))

  out="$(bash scripts/lib/run_check.sh "$id" "exercises/$id/solution.sh" --timeout 15 2>&1)"
  rc=$?
  summary="$(printf '%s\n' "$out" | grep -E '^(PASS|FAIL)  ' | tail -n 1)"
  if [ "$rc" -eq 0 ] && grep -q "^PASS  $id " <<<"$out"; then
    ok "$id · reference solution passes ($(checks_part "$summary"))"
  else
    bad "$id · reference solution did not pass (exit $rc)"
    printf '%s\n' "$out" | tail -n 15 | indent
  fi

  for kind in empty wrong; do
    out="$(bash scripts/lib/run_check.sh "$id" "$TMP_TEST/$kind.sh" --timeout 15 2>&1)"
    rc=$?
    summary="$(printf '%s\n' "$out" | grep -E '^(PASS|FAIL)  ' | tail -n 1)"
    if [ "$rc" -ne 0 ] && grep -q "^FAIL  $id " <<<"$out"; then
      ok "$id · $kind answer is rejected ($(checks_part "$summary"))"
    else
      bad "$id · $kind answer was NOT rejected (exit $rc)"
      printf '%s\n' "$out" | tail -n 12 | indent
    fi
  done
done < <(find exercises -mindepth 2 -maxdepth 2 -type d | sed 's|^exercises/||' | sort)
if [ "$ex_count" -eq 0 ]; then
  bad "no exercises were found under exercises/"
fi

# ---------------------------------------------------------------- 8. CLI + sandbox
section "Checker CLI and sandbox lifecycle"
list="$(./check --list 2>&1)"
rc=$?
listed="$(printf '%s\n' "$list" | grep -c '/ex[0-9][0-9] ' || true)"
if [ "$rc" -eq 0 ] && [ "$listed" -eq "$ex_count" ] && [ "$ex_count" -gt 0 ]; then
  ok "./check --list lists all $ex_count exercises"
else
  bad "./check --list failed or listed $listed of $ex_count exercises (exit $rc)"
fi

out="$(./check 01-unix-shell-and-help/ex99 2>&1)"
rc=$?
if [ "$rc" -eq 2 ] && grep -q 'no such exercise' <<<"$out"; then
  ok "./check rejects an unknown exercise id with exit status 2"
else
  bad "./check did not reject an unknown exercise id cleanly (exit $rc)"
fi

# Build a miniature lab so reset_lab.py can be exercised without touching the real workspace.
mini="$TMP_TEST/mini-lab"
mkdir -p "$mini/scripts" "$mini/data" "$mini/exercises/99-demo/ex01"
cp check "$mini/check"
cp scripts/reset_lab.py "$mini/scripts/reset_lab.py"
printf '{"id":"99-demo/ex01","fixtures":[]}\n' >"$mini/exercises/99-demo/ex01/exercise.json"
printf '#!/usr/bin/env bash\necho template\n' >"$mini/exercises/99-demo/ex01/answer.sh"

out="$(python3 scripts/reset_lab.py --root "$mini" 2>&1)"
rc=$?
if [ "$rc" -eq 0 ] && [ -x "$mini/workspace/99-demo/ex01/answer.sh" ] && grep -q template "$mini/workspace/99-demo/ex01/answer.sh"; then
  ok "reset_lab.py builds workspace/ from exercise templates with an executable answer.sh"
else
  bad "reset_lab.py did not create the miniature sandbox correctly (exit $rc)"
  printf '%s\n' "$out" | indent
fi

printf '#!/usr/bin/env bash\necho my-work\n' >"$mini/workspace/99-demo/ex01/answer.sh"
out="$(python3 scripts/reset_lab.py --root "$mini" --keep-answers 2>&1)"
rc=$?
if [ "$rc" -eq 0 ] && grep -q my-work "$mini/workspace/99-demo/ex01/answer.sh"; then
  ok "reset_lab.py --keep-answers preserves an existing answer.sh"
else
  bad "reset_lab.py --keep-answers did not preserve the answer (exit $rc)"
  printf '%s\n' "$out" | indent
fi

out="$(python3 scripts/reset_lab.py --root "$mini" 2>&1)"
rc=$?
if [ "$rc" -eq 0 ] && grep -q template "$mini/workspace/99-demo/ex01/answer.sh"; then
  ok "reset_lab.py without --keep-answers resets answer.sh to its template"
else
  bad "reset_lab.py did not reset the answer to its template (exit $rc)"
  printf '%s\n' "$out" | indent
fi

mkdir -p "$TMP_TEST/not-a-lab"
out="$(python3 scripts/reset_lab.py --root "$TMP_TEST/not-a-lab" 2>&1)"
rc=$?
if [ "$rc" -ne 0 ] && grep -q 'does not look like' <<<"$out"; then
  ok "reset_lab.py refuses a directory that is not the lab"
else
  bad "reset_lab.py did not refuse a directory that is not the lab (exit $rc)"
fi

# ---------------------------------------------------------------- summary
printf '\n----------------------------------------------------------------------\n'
printf 'tests: %d passed, %d failed, %d skipped\n' "$passed" "$failed" "$skipped"
if [ "$failed" -ne 0 ]; then
  printf 'RESULT: FAIL\n'
  exit 1
fi
printf 'RESULT: PASS\n'
exit 0
