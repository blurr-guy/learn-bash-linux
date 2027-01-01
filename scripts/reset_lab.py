#!/usr/bin/env python3
"""Recreate workspace/ — the student sandbox — safely.

For every exercise in exercises/<module>/exNN/ this creates:
    workspace/<module>/exNN/answer.sh      (starter template, executable)
    workspace/<module>/exNN/<fixtures...>  (pristine copies from data/)

Usage:
    reset_lab.py [--root DIR] [--keep-answers]

Refuses to touch anything that is not <root>/workspace inside a directory that
really is the lab (checked by the presence of check and scripts/reset_lab.py).
--keep-answers keeps any existing workspace/<module>/exNN/answer.sh files and
workspace/.lab-results.json; by default the sandbox starts fresh.
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path


def fail(msg: str) -> int:
    print(f"reset-lab: {msg}", file=sys.stderr)
    return 1


def copy_fixtures(exercise_dir: Path, dest: Path, data_dir: Path, ex: dict) -> int:
    count = 0
    for fixture in ex.get("fixtures", []):
        src = data_dir / fixture
        if not src.exists():
            raise FileNotFoundError(f"fixture data/{fixture} is missing (run scripts/generate-data.sh)")
        target = dest / fixture
        target.parent.mkdir(parents=True, exist_ok=True)
        if src.is_dir():
            shutil.copytree(src, target, dirs_exist_ok=True)
        else:
            shutil.copyfile(src, target)
        count += 1
    return count


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description="Recreate workspace/ for Unix & Bash Lab.")
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    ap.add_argument("--keep-answers", action="store_true", help="keep existing answer.sh files and .lab-results.json")
    args = ap.parse_args(argv)

    root = Path(args.root).resolve()
    workspace = root / "workspace"
    data_dir = root / "data"
    exercises_dir = root / "exercises"

    # ---- safety checks -----------------------------------------------------
    if workspace.resolve().parent != root or workspace.name != "workspace":
        return fail(f"refusing to touch unexpected path: {workspace}")
    if not (root / "check").is_file() or not (root / "scripts" / "reset_lab.py").is_file():
        return fail(f"{root} does not look like the Unix & Bash Lab repository")
    if not data_dir.is_dir():
        return fail("data/ is missing — run ./scripts/generate-data.sh first")
    if not exercises_dir.is_dir():
        return fail("exercises/ is missing — nothing to set up yet")

    # ---- collect what must survive --keep-answers --------------------------
    kept_answers: dict[str, bytes] = {}
    kept_results: bytes | None = None
    if args.keep_answers and workspace.is_dir():
        for old in sorted(workspace.glob("*/*/answer.sh")):
            rel = old.relative_to(workspace)
            if len(rel.parts) == 3:
                kept_answers[f"{rel.parts[0]}/{rel.parts[1]}"] = old.read_bytes()
        results = workspace / ".lab-results.json"
        if results.is_file():
            kept_results = results.read_bytes()

    # ---- recreate ----------------------------------------------------------
    if workspace.exists():
        shutil.rmtree(workspace)
    workspace.mkdir(mode=0o755)

    total_ex = 0
    total_fixtures = 0
    for module_dir in sorted(p for p in exercises_dir.iterdir() if p.is_dir()):
        for ex_dir in sorted(p for p in module_dir.iterdir() if p.is_dir()):
            ex_meta = ex_dir / "exercise.json"
            template = ex_dir / "answer.sh"
            if not ex_meta.is_file() or not template.is_file():
                continue
            ex = json.loads(ex_meta.read_text(encoding="utf-8"))
            ex_id = f"{module_dir.name}/{ex_dir.name}"
            dest = workspace / module_dir.name / ex_dir.name
            dest.mkdir(parents=True, exist_ok=True)
            try:
                total_fixtures += copy_fixtures(ex_dir, dest, data_dir, ex)
            except FileNotFoundError as exc:
                return fail(str(exc))
            answer = dest / "answer.sh"
            if ex_id in kept_answers:
                answer.write_bytes(kept_answers[ex_id])
            else:
                shutil.copyfile(template, answer)
            answer.chmod(0o755)
            total_ex += 1

    if kept_results is not None:
        (workspace / ".lab-results.json").write_bytes(kept_results)

    print(f"reset-lab: workspace ready — {total_ex} exercise sandbox(es), {total_fixtures} fixture copy(ies)")
    print(f"reset-lab: sandbox is {workspace}")
    if kept_answers:
        print(f"reset-lab: kept {len(kept_answers)} existing answer file(s)")
    else:
        print("reset-lab: every answer.sh starts from its template (pass --keep-answers next time to preserve your work)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
