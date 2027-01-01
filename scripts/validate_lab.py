#!/usr/bin/env python3
"""Static hygiene checks for the authored Unix & Bash Lab files.

Run from anywhere:  python3 scripts/validate_lab.py

Checks
  1. required files exist and are non-empty
  2. scripts that must be executable are executable
  3. every authored JSON document parses
  4. placeholder scan (TODO / FIXME / TBD / lorem ipsum) over lessons, quizzes,
     exercises, reference data and extra pages
  5. relative Markdown links resolve to real files
  6. lesson structure: balanced code fences and ::: callouts, skip markers have a reason
  7. no machine-specific absolute paths leaked into authored files
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

REQUIRED_FILES = [
    "README.md",
    "LICENSE",
    "CONTRIBUTING.md",
    "check",
    "start.sh",
    "setup-check.sh",
    "reset-lab.sh",
    "tests/run-all.sh",
    "tests/verify_lesson_examples.py",
    "scripts/build_manifest.py",
    "scripts/build-manifest.sh",
    "scripts/validate_lab.py",
    "scripts/generate-data.sh",
    "scripts/gen_data.py",
    "scripts/reset_lab.py",
    "scripts/record_result.py",
    "scripts/serve.py",
    "scripts/lib/checklib.sh",
    "scripts/lib/run_check.sh",
    "app/index.html",
    "reference/commands.json",
    "cheatsheet.md",
    "glossary.md",
    "thinking-like-a-shell-scripter.md",
]

PLACEHOLDER_RE = re.compile(r"\b(TODO|FIXME|TBD)\b|(?i:lorem ipsum)")
SKIP_RE = re.compile(r"<!--\s*verify:\s*skip\b(.*?)-->")
LINK_RE = re.compile(r"\[([^\]]+)\]\(([^)\s]+)\)")
INLINE_CODE_RE = re.compile(r"`[^`\n]*`")
CONTAINER_OPEN_RE = re.compile(r"^:::\s*([A-Za-z][\w-]*)")
CONTAINER_CLOSE_RE = re.compile(r"^:::\s*$")
FENCE_RE = re.compile(r"^```")
GENERATED = {"app/manifest.js", "app/search-index.js", "docs/CURRICULUM.md"}


def rel(path: Path) -> str:
    return path.relative_to(REPO).as_posix()


def authored_files() -> list[Path]:
    """All hand-written text files worth scanning for leaked paths and similar hygiene."""
    out: list[Path] = []
    patterns = [
        "content/**/*.md", "content/**/*.json",
        "quizzes/*.json",
        "exercises/**/*.json", "exercises/**/*.sh",
        "reference/*.json",
        "tests/*.py", "tests/*.sh",
        "scripts/*.py", "scripts/*.sh", "scripts/lib/*.sh",
        "docs/*.md",
        "app/*.html", "app/js/*.js", "app/styles/*.css",
        "capstones/**/*.json", "capstones/**/*.md",
        "assessments/**/*.json", "assessments/**/*.md",
        "*.md", "check", "*.sh",
    ]
    seen: set[Path] = set()
    for pattern in patterns:
        for p in sorted(REPO.glob(pattern)):
            if not p.is_file():
                continue
            r = rel(p)
            if r in GENERATED or r.startswith("data/") or r.startswith("workspace/"):
                continue
            if p in seen:
                continue
            seen.add(p)
            out.append(p)
    return out


def placeholder_files() -> list[Path]:
    """Files that ship as student-facing content and must never contain placeholder text."""
    out: list[Path] = []
    for pattern in (
        "content/**/*.md", "content/**/module.json",
        "quizzes/*.json",
        "exercises/**/exercise.json", "exercises/**/answer.sh",
        "reference/commands.json",
        "capstones/**/*.json", "assessments/**/*.json",
        "cheatsheet.md", "glossary.md", "thinking-like-a-shell-scripter.md",
    ):
        out.extend(p for p in sorted(REPO.glob(pattern)) if p.is_file())
    return out


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def markdown_files_for_links() -> list[Path]:
    files = list(sorted(REPO.glob("content/**/*.md")))
    files += list(sorted(REPO.glob("docs/*.md")))
    for name in ("cheatsheet.md", "glossary.md", "thinking-like-a-shell-scripter.md", "README.md", "CONTRIBUTING.md"):
        p = REPO / name
        if p.is_file():
            files.append(p)
    files += list(sorted(REPO.glob("capstones/**/*.md")))
    files += list(sorted(REPO.glob("assessments/**/*.md")))
    return [p for p in files if p.is_file() and rel(p) not in GENERATED]


class Report:
    def __init__(self) -> None:
        self.failures = 0
        self.passed = 0

    def check(self, title: str, problems: list[str], summary: str) -> None:
        if problems:
            self.failures += 1
            print(f"  [FAIL] {title}: {summary}")
            for problem in problems[:40]:
                print(f"         - {problem}")
            if len(problems) > 40:
                print(f"         ... and {len(problems) - 40} more")
        else:
            self.passed += 1
            print(f"  [ok]   {title}: {summary}")


def main() -> int:
    report = Report()
    print("Unix & Bash Lab — static validation")

    # 1. required files ------------------------------------------------------
    problems: list[str] = []
    for name in REQUIRED_FILES:
        p = REPO / name
        if not p.is_file():
            problems.append(f"{name} is missing")
        elif p.stat().st_size == 0:
            problems.append(f"{name} is empty")
    report.check("required files", problems, f"{len(REQUIRED_FILES)} expected files present")

    # 2. executable bits -----------------------------------------------------
    problems = []
    executables = [REPO / name for name in ("check", "start.sh", "setup-check.sh", "reset-lab.sh", "tests/run-all.sh", "tests/verify_lesson_examples.py")]
    executables += sorted(p for p in (REPO / "scripts").glob("*.sh"))
    executables += sorted(p for p in (REPO / "scripts" / "lib").glob("*.sh"))
    executables += sorted(p for p in (REPO / "scripts").glob("*.py"))
    executables += sorted((REPO / "exercises").glob("*/*/*.sh"))
    checked_exec = 0
    for p in executables:
        if not p.is_file():
            continue
        checked_exec += 1
        if not (p.stat().st_mode & 0o111):
            problems.append(f"{rel(p)} is not executable (run: chmod +x {rel(p)})")
    report.check("executable scripts", problems, f"{checked_exec} scripts are executable")

    # 3. JSON documents ------------------------------------------------------
    problems = []
    json_files: list[Path] = []
    for pattern in ("content/**/*.json", "quizzes/*.json", "exercises/**/*.json", "reference/*.json",
                    "capstones/**/*.json", "assessments/**/*.json"):
        json_files += sorted(p for p in REPO.glob(pattern) if p.is_file())
    for p in json_files:
        try:
            json.loads(read_text(p))
        except json.JSONDecodeError as exc:
            problems.append(f"{rel(p)}: invalid JSON ({exc})")
        except OSError as exc:
            problems.append(f"{rel(p)}: cannot read ({exc})")
    report.check("JSON documents", problems, f"{len(json_files)} files parse")

    # 4. placeholder scan ----------------------------------------------------
    problems = []
    scanned = 0
    for p in placeholder_files():
        scanned += 1
        try:
            text = read_text(p)
        except OSError as exc:
            problems.append(f"{rel(p)}: cannot read ({exc})")
            continue
        for number, line in enumerate(text.splitlines(), 1):
            if PLACEHOLDER_RE.search(line):
                problems.append(f"{rel(p)}:{number}: placeholder text: {line.strip()[:80]}")
    report.check("placeholder scan", problems, f"{scanned} content files are free of TODO/FIXME/TBD/lorem ipsum")

    # 5. relative links in Markdown -----------------------------------------
    problems = []
    links_checked = 0
    for p in markdown_files_for_links():
        text = read_text(p)
        in_fence = False
        for number, line in enumerate(text.splitlines(), 1):
            if FENCE_RE.match(line):
                in_fence = not in_fence
                continue
            if in_fence:
                continue
            stripped = INLINE_CODE_RE.sub("", line)
            for _label, target in LINK_RE.findall(stripped):
                if re.match(r"^(https?:|mailto:|#)", target):
                    continue
                clean = target.split("#", 1)[0].split("?", 1)[0]
                if not clean:
                    continue
                links_checked += 1
                resolved = (p.parent / clean).resolve()
                if not resolved.exists():
                    problems.append(f"{rel(p)}:{number}: broken relative link '{target}'")
    report.check("local Markdown links", problems, f"{links_checked} relative links resolve")

    # 6. lesson structure ----------------------------------------------------
    problems = []
    lesson_files = sorted(REPO.glob("content/**/*.md"))
    for p in lesson_files:
        text = read_text(p)
        fence_open = False
        containers = 0
        for number, line in enumerate(text.splitlines(), 1):
            if FENCE_RE.match(line):
                fence_open = not fence_open
                continue
            if fence_open:
                continue
            if CONTAINER_OPEN_RE.match(line):
                containers += 1
            elif CONTAINER_CLOSE_RE.match(line):
                containers -= 1
                if containers < 0:
                    problems.append(f"{rel(p)}:{number}: closing ':::' without an opening callout")
                    containers = 0
            m = SKIP_RE.search(line)
            if m and not m.group(1).strip():
                problems.append(f"{rel(p)}:{number}: verify skip marker has no reason")
        if fence_open:
            problems.append(f"{rel(p)}: code fence is never closed")
        if containers != 0:
            problems.append(f"{rel(p)}: {containers} callout(s) are never closed")
    report.check("lesson structure", problems, f"{len(lesson_files)} lesson files have balanced fences/callouts and reasoned skip markers")

    # 7. machine-specific leaks ---------------------------------------------
    problems = []
    leak_tokens = ["dhakad" + "-psl", "/tmp/" + "opencode", "/home/" + "dhakad"]
    leak_scanned = 0
    for p in authored_files():
        if rel(p) == "scripts/validate_lab.py":
            continue
        leak_scanned += 1
        try:
            text = read_text(p)
        except OSError:
            continue
        for token in leak_tokens:
            if token in text:
                problems.append(f"{rel(p)}: contains machine-specific path fragment '{token}'")
    report.check("no machine-specific paths", problems, f"{leak_scanned} authored files are clean")

    print()
    if report.failures:
        print(f"validate-lab: {report.failures} check(s) FAILED, {report.passed} passed.")
        return 1
    print(f"validate-lab: all {report.passed} checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
