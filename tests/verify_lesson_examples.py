#!/usr/bin/env python3
"""Verify the `transcript` code blocks in the lesson Markdown.

How a transcript block is read
------------------------------
    $ command to type
    expected output line 1
    expected output line 2

* A line starting with "$ " is a command; every other line (except notes) is output the
  command is expected to print on standard output.
* A line starting with "# " is a human note and is ignored.
* A block with no "$ " command at all (for example a prompt display) is skipped silently.
* The HTML comment `<!-- verify: skip reason -->` placed before a transcript marks it as
  illustrative: the block is not executed, but the skip and its reason are reported.

Every command of a block runs in ONE persistent `bash --noprofile --norc` session in a fresh
scratch directory (HOME is a sibling fake home outside the scratch directory) with a fixed
environment: TZ=UTC, LC_ALL=C.UTF-8, LANG=C.UTF-8, SHELL=/bin/bash, USER=student,
LOGNAME=student, TERM=dumb. Output is compared after stripping trailing whitespace from each
line and trailing blank lines; leading whitespace is significant.

Usage: verify_lesson_examples.py [MODULE_ID ...]
Exit status: 0 if every executed block matches, 1 otherwise.
"""

from __future__ import annotations

import argparse
import os
import re
import select
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
FENCE_OPEN = re.compile(r"^```(.*)$")
FENCE_CLOSE = re.compile(r"^```\s*$")
SKIP_RE = re.compile(r"<!--\s*verify:\s*skip\b(.*?)-->")
MARKER_PREFIX = "__UBL_TRANSCRIPT_DONE_"
COMMAND_TIMEOUT = 20


def normalize(text: str) -> str:
    """Strip trailing whitespace per line and trailing blank lines; keep leading whitespace."""
    lines = [line.rstrip() for line in text.replace("\r\n", "\n").replace("\r", "\n").split("\n")]
    while lines and lines[-1] == "":
        lines.pop()
    return "\n".join(lines)


def extract_blocks(path: Path) -> list[dict]:
    """Return every fenced `transcript` block in *path* with its skip marker (if any)."""
    lines = path.read_text(encoding="utf-8").splitlines()
    blocks: list[dict] = []
    pending_skip: str | None = None
    i = 0
    while i < len(lines):
        line = lines[i]
        skip_match = SKIP_RE.search(line)
        if skip_match:
            pending_skip = skip_match.group(1).strip() or "(no reason given)"
            i += 1
            continue
        fence = FENCE_OPEN.match(line)
        if not fence:
            i += 1
            continue
        info = fence.group(1).strip().split()
        lang = info[0].lower() if info else ""
        start_line = i + 1
        i += 1
        body: list[str] = []
        while i < len(lines) and not FENCE_CLOSE.match(lines[i]):
            body.append(lines[i])
            i += 1
        i += 1  # skip the closing fence (or move past end of file)
        if lang == "transcript":
            blocks.append({"line": start_line, "body": body, "skip": pending_skip})
            pending_skip = None
    return blocks


def parse_transcript(lines: list[str]) -> tuple[list[dict], int]:
    """Split transcript lines into commands (with expected output) and a count of note lines."""
    commands: list[dict] = []
    notes = 0
    for raw in lines:
        line = raw.rstrip("\r")
        if line.startswith("$ "):
            commands.append({"cmd": line[2:].rstrip(), "expected": []})
        elif re.match(r"^\$\s*$", line):
            commands.append({"cmd": "", "expected": []})
        elif line.startswith("# "):
            notes += 1
        elif commands:
            commands[-1]["expected"].append(line)
        # Anything before the first command (blank lines, stray text) is ignored.
    return commands, notes


class BashSession:
    """A persistent non-interactive Bash process whose output is split per command."""

    def __init__(self, cwd: Path, home: Path) -> None:
        env = {k: v for k, v in os.environ.items()
               if k not in ("BASH_ENV", "ENV", "CDPATH", "PROMPT_COMMAND", "PS1", "PS2", "PWD", "OLDPWD")}
        env.update({
            "HOME": str(home),
            "TZ": "UTC",
            "LC_ALL": "C.UTF-8",
            "LANG": "C.UTF-8",
            "SHELL": "/bin/bash",
            "USER": "student",
            "LOGNAME": "student",
            "TERM": "dumb",
        })
        self._errfile = tempfile.TemporaryFile()
        self.proc = subprocess.Popen(
            ["bash", "--noprofile", "--norc"],
            cwd=str(cwd),
            env=env,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=self._errfile,
            bufsize=0,
        )
        self._buf = b""
        self._counter = 0

    def run(self, command: str) -> str:
        """Run one command line and return everything it wrote to stdout."""
        self._counter += 1
        marker = f"{MARKER_PREFIX}{self._counter}__".encode()
        # The leading newline puts the marker on its own line even if the command's
        # output did not end with one.
        payload = command.encode() + b"\n" + b"printf '\\n%s\\n' '" + marker + b"'\n"
        try:
            assert self.proc.stdin is not None and self.proc.stdout is not None
            self.proc.stdin.write(payload)
            self.proc.stdin.flush()
        except (BrokenPipeError, OSError) as exc:
            raise RuntimeError(f"the Bash session ended before running: {command} ({exc})") from exc

        needle = b"\n" + marker + b"\n"
        deadline = time.monotonic() + COMMAND_TIMEOUT
        fd = self.proc.stdout.fileno()
        while needle not in self._buf:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise RuntimeError(f"command timed out after {COMMAND_TIMEOUT}s: {command}")
            ready, _, _ = select.select([fd], [], [], remaining)
            if not ready:
                continue
            chunk = os.read(fd, 65536)
            if not chunk:
                raise RuntimeError(f"the Bash session exited while running: {command}")
            self._buf += chunk
        idx = self._buf.index(needle)
        out = self._buf[:idx]
        self._buf = self._buf[idx + len(needle):]
        return out.decode("utf-8", "replace")

    def stderr_text(self) -> str:
        self._errfile.flush()
        position = self._errfile.tell()
        self._errfile.seek(0)
        data = self._errfile.read()
        self._errfile.seek(position)
        return data.decode("utf-8", "replace")

    def close(self) -> None:
        try:
            if self.proc.stdin is not None:
                self.proc.stdin.write(b"exit\n")
                self.proc.stdin.flush()
        except (BrokenPipeError, OSError):
            pass
        try:
            self.proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            self.proc.kill()
            self.proc.wait()
        self._errfile.close()


def excerpt(text: str, limit: int = 12) -> list[str]:
    lines = text.split("\n")
    shown = lines[:limit]
    if len(lines) > limit:
        shown.append(f"... ({len(lines) - limit} more line(s))")
    return shown


def indent_block(text: str, limit: int = 12) -> str:
    out = []
    for line in excerpt(text, limit):
        out.append("        | " + line)
    return "\n".join(out) if out else "        | (empty)"


def verify_block(commands: list[dict], scratch_root: Path, prefix: str):
    """Run all commands of one block in a fresh scratch directory.

    Returns (ok, report) where report is a list of failure strings (one per mismatching command).
    """
    base = Path(tempfile.mkdtemp(prefix=prefix, dir=str(scratch_root)))
    run_dir = base / "run"
    home_dir = base / "home"
    run_dir.mkdir()
    home_dir.mkdir()
    session = BashSession(run_dir, home_dir)
    failures: list[str] = []
    stderr_before = ""
    try:
        for number, item in enumerate(commands, 1):
            try:
                raw = session.run(item["cmd"])
            except RuntimeError as exc:
                failures.append(f"command {number} `{item['cmd']}`: {exc}")
                break
            want = normalize("\n".join(item["expected"]))
            got = normalize(raw)
            if want != got:
                stderr_now = session.stderr_text()
                err_tail = stderr_now[len(stderr_before):].strip()
                stderr_before = stderr_now
                detail = [
                    f"command {number} `{item['cmd']}` produced different output",
                    "      expected:",
                    indent_block(want),
                    "      got:",
                    indent_block(got),
                ]
                if err_tail:
                    detail += ["      stderr from the session:", indent_block(err_tail, 6)]
                failures.append("\n".join(detail))
                break  # later commands in the block depend on this one
    finally:
        session.close()
        shutil.rmtree(base, ignore_errors=True)
    return (not failures), failures


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Verify transcript blocks in lesson Markdown.")
    parser.add_argument("modules", nargs="*", help="module ids to check (default: all under content/)")
    args = parser.parse_args(argv)

    content = REPO / "content"
    if not content.is_dir():
        print("verify-lessons: content/ is missing", file=sys.stderr)
        return 1
    if args.modules:
        module_dirs = [content / m for m in args.modules]
        for d in module_dirs:
            if not d.is_dir():
                print(f"verify-lessons: no such module directory: {d}", file=sys.stderr)
                return 2
    else:
        module_dirs = sorted(p for p in content.iterdir() if p.is_dir() and not p.name.startswith("_"))
    files: list[Path] = []
    for d in module_dirs:
        files.extend(sorted(p for p in d.glob("*.md")))

    # Scratch space lives with the other checker scratch directories and is removed afterwards.
    workspace = REPO / "workspace"
    check_dir = workspace / ".check"
    scratch_root = check_dir / "lessons"
    scratch_root.mkdir(parents=True, exist_ok=True)

    checked_blocks = skipped_blocks = display_blocks = checked_commands = 0
    failures: list[str] = []
    try:
        for path in files:
            rel = path.relative_to(REPO).as_posix()
            try:
                blocks = extract_blocks(path)
            except OSError as exc:
                failures.append(f"{rel}: cannot read file ({exc})")
                continue
            for index, block in enumerate(blocks, 1):
                commands, _notes = parse_transcript(block["body"])
                if not commands:
                    display_blocks += 1  # e.g. a prompt illustration, not a runnable example
                    continue
                where = f"{rel}:{block['line']} block {index}"
                if block["skip"]:
                    skipped_blocks += 1
                    print(f"  skip  {where} — {block['skip']}")
                    continue
                prefix = f"{path.parent.name}__{path.stem}__b{index:02d}__"
                ok, report = verify_block(commands, scratch_root, prefix)
                if ok:
                    checked_blocks += 1
                    checked_commands += len(commands)
                    print(f"  ok    {where} ({len(commands)} command{'s' if len(commands) != 1 else ''})")
                else:
                    failures.append(f"{where}:\n" + "\n".join(report))
                    print(f"  FAIL  {where}")
    finally:
        # Remove our scratch directory; remove parents only if they are empty (never delete work).
        for d in (scratch_root, check_dir, workspace):
            try:
                os.rmdir(d)
            except OSError:
                break

    print()
    print(f"lessons: {checked_blocks} block(s) verified ({checked_commands} commands), "
          f"{skipped_blocks} skipped with reason, {display_blocks} display-only block(s).")
    if failures:
        print(f"lessons: {len(failures)} block(s) FAILED:")
        for failure in failures:
            print(f"  - {failure}")
        return 1
    print("lessons: every executed transcript matched its expected output.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
