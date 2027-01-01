#!/usr/bin/env python3
"""Build app/manifest.js, app/search-index.js and docs/CURRICULUM.md.

Sources of truth (all authored by hand):
  content/<module-id>/module.json      module metadata and section list
  content/<module-id>/NN-*.md          lesson sections (Markdown)
  quizzes/<module-id>.json             quiz questions
  exercises/<module-id>/exNN/          exercise.json, answer.sh, solution.sh, check.sh
  reference/commands.json              command reference
  reference/glossary.md? (no: glossary.md, cheatsheet.md, thinking-like-a-shell-scripter.md)
  capstones/<slug>/capstone.json       capstone briefs (optional until built)
  assessments/<slug>/exam.json         final exams (optional until built)
  data/                                generated fixtures (for fixture validation)

Usage:
  python3 scripts/build_manifest.py           # validate, then write outputs
  python3 scripts/build_manifest.py --check   # validate, fail if outputs are stale
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent

SITE = {
    "title": "Unix & Bash Lab",
    "shortTitle": "unix-bash-lab",
    "tagline": "Learn the shell by living in it.",
    "version": "1.0.0",
}

PARTS = [
    {"id": "A", "title": "Unix Foundations", "range": "01–18",
     "tagline": "Files, permissions, pipes, text tools and processes — the ground Bash stands on."},
    {"id": "B", "title": "Bash Scripting", "range": "19–33",
     "tagline": "From your first shebang to safe scripts that handle real CSV, logs, JSON, networks and audits."},
    {"id": "C", "title": "The C Environment", "range": "34–38",
     "tagline": "Compile, link, debug and manage memory — the C toolchain, from first compile to processes and signals."},
    {"id": "D", "title": "Capstones & Exams", "range": "C1–C7",
     "tagline": "Seven projects that prove it, and three final exams that check what you can build."},
]

EXTRAS = [
    {"id": "reference", "title": "Command Reference", "route": "/reference",
     "file": "reference/commands.json",
     "summary": "Every command taught in the lab: syntax, one-line description, example, and the module that teaches it."},
    {"id": "cheatsheet", "title": "Cheat Sheet", "route": "/cheatsheet",
     "file": "cheatsheet.md",
     "summary": "A printable revision sheet: syntax, tests, expansions and the traps everyone falls into."},
    {"id": "glossary", "title": "Glossary", "route": "/glossary",
     "file": "glossary.md",
     "summary": "Plain-language definitions of the terms the lab uses, from argument to zombie process."},
    {"id": "guide", "title": "Think Like a Shell Scripter", "route": "/guide",
     "file": "thinking-like-a-shell-scripter.md",
     "summary": "The mental model: how to break a problem down the Unix way, before you type a single command."},
]

DIFFICULTIES = ["Easy", "Medium", "Hard", "Challenge"]
EXERCISE_MIN = {"Easy": 1, "Medium": 2, "Hard": 2, "Challenge": 1}
QUESTION_TYPES = {"mcq", "multi", "truefalse", "fill", "output", "order"}
MODULE_ID_RE = re.compile(r"^(\d{2})-([a-z0-9]+(?:-[a-z0-9]+)*)$")
EX_DIR_RE = re.compile(r"^ex(\d{2})$")
PLACEHOLDER_RE = re.compile(r"\b(TODO|FIXME|TBD)\b|(?i:lorem ipsum)")


class Problems:
    def __init__(self) -> None:
        self.items: list[str] = []

    def add(self, where: str, msg: str) -> None:
        self.items.append(f"{where}: {msg}")

    def __bool__(self) -> bool:
        return bool(self.items)


def load_json(path: Path, problems: Problems):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        problems.add(str(path.relative_to(REPO)), "file is missing")
    except json.JSONDecodeError as exc:
        problems.add(str(path.relative_to(REPO)), f"invalid JSON: {exc}")
    return None


def strip_markdown(md: str) -> tuple[str, list[str]]:
    headings: list[str] = []
    out: list[str] = []
    for line in md.splitlines():
        if line.startswith("```"):
            continue
        m = re.match(r"^(#{1,6})\s+(.*)$", line)
        if m:
            title = m.group(2).strip()
            headings.append(title)
            out.append(title)
            continue
        if line.startswith(":::"):
            continue
        s = re.sub(r"<!--.*?-->", " ", line)
        s = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", s)
        s = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", s)
        s = re.sub(r"[`*_>#|]", " ", s)
        out.append(s)
    text = "\n".join(out)
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n{2,}", "\n", text)
    return text.strip(), headings


def plain_inline(text: str) -> str:
    """Strip inline Markdown (code spans, emphasis, links) for search titles."""
    s = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", str(text))
    s = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", s)
    s = re.sub(r"`([^`]*)`", r"\1", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"\1", s)
    s = re.sub(r"\*([^*]+)\*", r"\1", s)
    return re.sub(r"\s+", " ", s).strip()


def read_text(path: Path, problems: Problems) -> str:
    try:
        return path.read_text(encoding="utf-8")
    except FileNotFoundError:
        problems.add(str(path.relative_to(REPO)), "file is missing")
    return ""


def validate_questions(mod_id: str, quiz: dict, problems: Problems) -> list[dict]:
    where = f"quizzes/{mod_id}.json"
    questions = quiz.get("questions")
    if not isinstance(questions, list):
        problems.add(where, "questions must be a list")
        return []
    if len(questions) < 8:
        problems.add(where, f"needs at least 8 questions (found {len(questions)})")
    seen: set[str] = set()
    for i, q in enumerate(questions, 1):
        tag = f"{where} q{i}"
        if not isinstance(q, dict):
            problems.add(tag, "question must be an object")
            continue
        qid = q.get("id")
        if not qid or qid in seen:
            problems.add(tag, f"missing or duplicate id {qid!r}")
        seen.add(qid)
        qtype = q.get("type")
        if qtype not in QUESTION_TYPES:
            problems.add(tag, f"unknown type {qtype!r}")
        if not q.get("prompt"):
            problems.add(tag, "missing prompt")
        if not q.get("explanation"):
            problems.add(tag, "missing explanation")
        if qtype == "mcq":
            opts = q.get("options")
            if not isinstance(opts, list) or len(opts) < 2:
                problems.add(tag, "mcq needs at least 2 options")
            elif not isinstance(q.get("answer"), int) or not 0 <= q["answer"] < len(opts):
                problems.add(tag, "mcq answer must be a valid option index")
        elif qtype == "multi":
            opts = q.get("options")
            ans = q.get("answer")
            if not isinstance(opts, list) or len(opts) < 2:
                problems.add(tag, "multi needs at least 2 options")
            elif not isinstance(ans, list) or not ans or any(not isinstance(a, int) or not 0 <= a < len(opts) for a in ans):
                problems.add(tag, "multi answer must be a non-empty list of valid option indices")
            elif len(set(ans)) != len(ans):
                problems.add(tag, "multi answer contains duplicates")
        elif qtype == "truefalse":
            if not isinstance(q.get("answer"), bool):
                problems.add(tag, "truefalse answer must be true or false")
        elif qtype in ("fill", "output"):
            acc = q.get("accept")
            if not isinstance(acc, list) or not acc or any(not isinstance(a, str) or not a for a in acc):
                problems.add(tag, f"{qtype} needs a non-empty accept list of strings")
        elif qtype == "order":
            items = q.get("items")
            if not isinstance(items, list) or len(items) < 3 or any(not isinstance(x, str) or not x for x in items):
                problems.add(tag, "order needs at least 3 non-empty items")
    return questions


def collect_modules(problems: Problems):
    modules: list[dict] = []
    content_dir = REPO / "content"
    if not content_dir.is_dir():
        return modules, [], []
    for mdir in sorted(p for p in content_dir.iterdir() if p.is_dir() and not p.name.startswith("_")):
        mod_id = mdir.name
        where = f"content/{mod_id}/module.json"
        meta = load_json(mdir / "module.json", problems)
        if meta is None:
            continue
        for key in ("id", "num", "part", "title", "tagline", "level", "minutes", "objectives", "prerequisites", "sections"):
            if key not in meta:
                problems.add(where, f"missing key {key!r}")
        if meta.get("id") != mod_id:
            problems.add(where, f"id {meta.get('id')!r} does not match folder name")
        m = MODULE_ID_RE.match(mod_id)
        if not m:
            problems.add(where, "folder name must look like 01-some-slug")
        elif meta.get("num") != int(m.group(1)):
            problems.add(where, f"num {meta.get('num')!r} should be {int(m.group(1))}")
        if meta.get("part") not in ("A", "B", "C"):
            problems.add(where, f"part {meta.get('part')!r} must be A, B or C")
        if not isinstance(meta.get("objectives"), list) or len(meta.get("objectives") or []) < 3:
            problems.add(where, "objectives must list at least 3 items")

        sections_meta = meta.get("sections") or []
        md_files = sorted(p.name for p in mdir.glob("*.md"))
        listed = [s.get("file") for s in sections_meta if isinstance(s, dict)]
        for f in listed:
            if f not in md_files:
                problems.add(where, f"section file {f!r} does not exist")
        for f in md_files:
            if f not in listed:
                problems.add(where, f"{f!r} exists on disk but is not listed in sections")
        if len(sections_meta) < 3:
            problems.add(where, "needs at least 3 sections")

        sections = []
        search_entries = []
        for idx, s in enumerate(sections_meta, 1):
            if not isinstance(s, dict) or "file" not in s or "title" not in s:
                problems.add(where, f"section #{idx} needs file and title")
                continue
            fname = s["file"]
            if not re.match(r"^\d{2}-[a-z0-9-]+\.md$", fname):
                problems.add(where, f"section file {fname!r} must look like NN-lowercase-slug.md")
            sid = fname[:-3]
            rel = f"content/{mod_id}/{fname}"
            text = read_text(mdir / fname, problems)
            body = re.sub(r"<!--.*?-->", "", text, flags=re.S).strip()
            if len(body) < 300:
                problems.add(f"content/{mod_id}/{fname}", "section looks too short (under 300 characters)")
            plain, heads = strip_markdown(text)
            if PLACEHOLDER_RE.search(text):
                problems.add(f"content/{mod_id}/{fname}", "contains placeholder text")
            sections.append({"id": sid, "num": idx, "title": s["title"], "file": rel})
            search_entries.append({
                "k": "lesson", "module": mod_id, "section": sid, "title": s["title"],
                "sub": f"{meta.get('num', 0):02d} · {meta.get('title', mod_id)}",
                "headings": heads[1:12], "text": plain[:4500],
                "href": f"#/module/{mod_id}/learn/{sid}",
            })

        quiz_rel = f"quizzes/{mod_id}.json"
        quiz = load_json(REPO / quiz_rel, problems)
        questions: list[dict] = []
        if quiz is not None:
            if quiz.get("module") != mod_id:
                problems.add(quiz_rel, f"module field should be {mod_id!r}")
            questions = validate_questions(mod_id, quiz, problems)
            for i, q in enumerate(questions, 1):
                opts = q.get("options") or q.get("items") or []
                text = plain_inline(" ".join([str(q.get("prompt", "")), " ".join(map(str, opts)), str(q.get("explanation", ""))]))
                search_entries.append({
                    "k": "quiz", "module": mod_id, "section": None,
                    "title": f"Quiz Q{i}: {plain_inline(q.get('prompt', ''))[:90]}",
                    "sub": f"{meta.get('num', 0):02d} · {meta.get('title', mod_id)} · quiz",
                    "headings": [], "text": text[:600],
                    "href": f"#/module/{mod_id}/practice/quiz",
                })

        modules.append({
            "meta": meta, "sections": sections, "quiz_count": len(questions), "search": search_entries,
        })
    return modules, [], []


def collect_exercises(modules: list[dict], problems: Problems) -> tuple[list[dict], dict]:
    by_module = {m["meta"]["id"]: m for m in modules}
    summaries: dict[str, dict] = {}
    ex_root = REPO / "exercises"
    if ex_root.is_dir():
        for mdir in sorted(p for p in ex_root.iterdir() if p.is_dir()):
            mod_id = mdir.name
            if mod_id not in by_module:
                problems.add(f"exercises/{mod_id}", "module folder has no content/<module-id>/module.json")
            ex_dirs = sorted(p for p in mdir.iterdir() if p.is_dir())
            for exdir in ex_dirs:
                gn = exdir.name
                if not EX_DIR_RE.match(gn):
                    problems.add(f"exercises/{mod_id}/{gn}", "exercise folder must be named exNN (two digits)")
                    continue
                ex_id = f"{mod_id}/{gn}"
                where = f"exercises/{ex_id}/exercise.json"
                ex = load_json(exdir / "exercise.json", problems)
                if ex is None:
                    continue
                for key in ("id", "title", "difficulty", "prompt", "requirements", "hints", "solution_explanation"):
                    if key not in ex:
                        problems.add(where, f"missing key {key!r}")
                if ex.get("id") != ex_id:
                    problems.add(where, f"id should be {ex_id!r}")
                if ex.get("difficulty") not in DIFFICULTIES:
                    problems.add(where, f"difficulty must be one of {DIFFICULTIES}")
                reqs = ex.get("requirements")
                if not isinstance(reqs, list) or not reqs:
                    problems.add(where, "requirements must be a non-empty list")
                hints = ex.get("hints")
                if not isinstance(hints, list) or len(hints) != 3 or any(not str(h).strip() for h in hints):
                    problems.add(where, "hints must be exactly 3 non-empty strings")
                for req_file in ("answer.sh", "solution.sh", "check.sh"):
                    if not (exdir / req_file).is_file():
                        problems.add(f"exercises/{ex_id}", f"{req_file} is missing")
                for name in ("solution.sh", "check.sh"):
                    p = exdir / name
                    if p.is_file() and p.stat().st_size < 20:
                        problems.add(f"exercises/{ex_id}/{name}", "file looks empty")
                fixtures = ex.get("fixtures", [])
                if not isinstance(fixtures, list):
                    problems.add(where, "fixtures must be a list")
                    fixtures = []
                for fx in fixtures:
                    if not (REPO / "data" / fx).exists():
                        problems.add(where, f"fixture {fx!r} does not exist under data/")
                if PLACEHOLDER_RE.search(json.dumps(ex)):
                    problems.add(where, "contains placeholder text")
                exnum = int(gn[2:])
                summaries[ex_id] = {
                    "id": ex_id, "module": mod_id, "slug": gn, "num": exnum,
                    "title": ex.get("title", ex_id), "difficulty": ex.get("difficulty", "Medium"),
                    "minutes": ex.get("minutes", 10),
                }

    # attach to modules, check id continuity and difficulty mix
    for m in modules:
        mid = m["meta"]["id"]
        exs = sorted((s for s in summaries.values() if s["module"] == mid), key=lambda s: s["num"])
        for want, got in enumerate(exs, 1):
            if got["num"] != want:
                problems.add(f"exercises/{mid}", f"exercise numbering has a gap: expected ex{want:02d}, found {got['slug']}")
        if len(exs) < 6:
            problems.add(f"exercises/{mid}", f"needs at least 6 exercises (found {len(exs)})")
        counts = {d: 0 for d in DIFFICULTIES}
        for e in exs:
            counts[e["difficulty"]] = counts.get(e["difficulty"], 0) + 1
        for d, need in EXERCISE_MIN.items():
            if counts.get(d, 0) < need:
                problems.add(f"exercises/{mid}", f"needs at least {need} {d} exercise(s), found {counts.get(d, 0)}")
        m["exercises"] = [e["id"] for e in exs]
    return [summaries[k] for k in sorted(summaries)], summaries


def collect_extras(problems: Problems) -> tuple[list[dict], list[dict]]:
    extras: list[dict] = []
    search: list[dict] = []
    known_modules = {p.parent.name for p in (REPO / "content").glob("*/module.json")}
    for ex in EXTRAS:
        path = REPO / ex["file"]
        if not path.is_file():
            problems.add(ex["file"], "extra page file is missing")
            continue
        extras.append(dict(ex))
        if ex["id"] == "reference":
            data = load_json(path, problems)
            if data is None:
                continue
            cats = data.get("categories", [])
            cmds = data.get("commands", [])
            seen = set()
            for c in cmds:
                cname = c.get("name", "?")
                tag = f"{ex['file']} [{cname}]"
                for key in ("name", "synopsis", "category", "summary", "example", "module"):
                    if not c.get(key):
                        problems.add(tag, f"missing {key!r}")
                if c.get("category") not in cats:
                    problems.add(tag, f"unknown category {c.get('category')!r}")
                if cname in seen:
                    problems.add(tag, "duplicate command name")
                seen.add(cname)
                if c.get("module") and c["module"] not in known_modules:
                    problems.add(tag, f"unknown module {c['module']!r}")
                text = plain_inline(" ".join(str(c.get(k, "")) for k in ("name", "synopsis", "summary", "example", "category")))
                search.append({
                    "k": "command", "module": c.get("module"), "section": None,
                    "title": f"{cname} — {plain_inline(c.get('summary', ''))[:90]}",
                    "sub": f"command · {c.get('category', '')}", "headings": [],
                    "text": text[:500], "href": f"#/reference?cmd={cname}",
                })
        else:
            md = read_text(path, problems)
            plain, heads = strip_markdown(md)
            if PLACEHOLDER_RE.search(md):
                problems.add(ex["file"], "contains placeholder text")
            search.append({
                "k": "page", "module": None, "section": None, "title": ex["title"],
                "sub": ex["summary"], "headings": heads[:12], "text": plain[:6000],
                "href": f"#/{ex['id']}",
            })
    return extras, search


def validate_capstone(cdir: Path, meta: dict, known_modules: set[str], problems: Problems) -> None:
    slug = cdir.name
    where = f"capstones/{slug}/capstone.json"
    if meta.get("slug") != slug:
        problems.add(where, f"slug {meta.get('slug')!r} does not match folder name {slug!r}")
    if not isinstance(meta.get("id"), int) or meta.get("id", 0) < 1:
        problems.add(where, "id must be a positive integer")
    for key in ("title", "summary", "scenario", "level", "brief", "starterDir"):
        if not isinstance(meta.get(key), str) or not meta.get(key, "").strip():
            problems.add(where, f"missing or empty {key!r}")
    if not isinstance(meta.get("minutes"), int) or meta.get("minutes", 0) < 10:
        problems.add(where, "minutes must be an integer of at least 10")
    for key in ("modules", "starter", "deliverables", "checklist", "rubric"):
        val = meta.get(key)
        if not isinstance(val, list) or not val:
            problems.add(where, f"{key!r} must be a non-empty list")
    for key in ("modules", "starter", "deliverables", "checklist"):
        for item in meta.get(key) if isinstance(meta.get(key), list) else []:
            if not isinstance(item, str) or not item.strip():
                problems.add(where, f"{key!r} entries must be non-empty strings")
    for mid in meta.get("modules") if isinstance(meta.get("modules"), list) else []:
        if isinstance(mid, str) and mid not in known_modules:
            problems.add(where, f"module {mid!r} does not exist under content/")
    brief = meta.get("brief")
    if isinstance(brief, str) and brief:
        brief_path = cdir / brief
        if not brief_path.is_file():
            problems.add(where, f"brief file {brief!r} is missing")
        elif len(re.sub(r"<!--.*?-->", "", read_text(brief_path, problems), flags=re.S).strip()) < 300:
            problems.add(where, f"brief file {brief!r} looks too short (under 300 characters)")
    sdir = meta.get("starterDir")
    starter_root = cdir / sdir if isinstance(sdir, str) and sdir else None
    if starter_root is not None and not starter_root.is_dir():
        problems.add(where, f"starter folder {sdir!r} is missing")
    elif starter_root is not None:
        for rel in meta.get("starter") if isinstance(meta.get("starter"), list) else []:
            if isinstance(rel, str) and not (starter_root / rel).is_file():
                problems.add(where, f"starter file {rel!r} is missing under {sdir}/")
    rubric = meta.get("rubric") if isinstance(meta.get("rubric"), list) else []
    if rubric:
        total_weight = 0
        for i, row in enumerate(rubric, 1):
            if not isinstance(row, dict):
                problems.add(where, f"rubric row {i} must be an object")
                continue
            for key in ("criterion", "detail"):
                if not isinstance(row.get(key), str) or not row.get(key, "").strip():
                    problems.add(where, f"rubric row {i} missing {key!r}")
            w = row.get("weight")
            if not isinstance(w, int) or w <= 0:
                problems.add(where, f"rubric row {i} weight must be a positive integer")
            else:
                total_weight += w
        if total_weight != 100:
            problems.add(where, f"rubric weights must add up to 100 (got {total_weight})")
    if not isinstance(meta.get("checklist"), list) or not meta.get("checklist"):
        problems.add(where, "checklist must be non-empty")
    if PLACEHOLDER_RE.search(json.dumps(meta)):
        problems.add(where, "contains placeholder text")


def validate_exam(edir: Path, meta: dict, known_modules: set[str], problems: Problems) -> None:
    slug = edir.name
    where = f"assessments/{slug}/exam.json"
    if meta.get("slug") != slug:
        problems.add(where, f"slug {meta.get('slug')!r} does not match folder name {slug!r}")
    for key in ("id", "title", "summary", "instructions"):
        if not isinstance(meta.get(key), str) or not meta.get(key, "").strip():
            problems.add(where, f"missing or empty {key!r}")
    if not isinstance(meta.get("minutes"), int) or meta.get("minutes", 0) < 10:
        problems.add(where, "minutes must be an integer of at least 10")
    pp = meta.get("passPercent")
    if not isinstance(pp, int) or not 1 <= pp <= 100:
        problems.add(where, "passPercent must be an integer from 1 to 100")
    cov = meta.get("coverage")
    if not isinstance(cov, list) or not cov:
        problems.add(where, "coverage must be a non-empty list of module ids")
    else:
        for mid in cov:
            if not isinstance(mid, str) or mid not in known_modules:
                problems.add(where, f"coverage module {mid!r} does not exist under content/")
    sections = meta.get("sections")
    if not isinstance(sections, list) or not sections:
        problems.add(where, "sections must be a non-empty list")
        return
    if len(sections) != 4:
        problems.add(where, f"expected 4 sections (found {len(sections)})")
    seen_qids: set[str] = set()
    total_questions = 0
    objective_marks = 0
    written_marks = 0
    for si, sec in enumerate(sections, 1):
        if not isinstance(sec, dict):
            problems.add(where, f"section {si} must be an object")
            continue
        for key in ("id", "title"):
            if not isinstance(sec.get(key), str) or not sec.get(key, "").strip():
                problems.add(where, f"section {si} missing {key!r}")
        kind = sec.get("kind")
        if kind not in ("objective", "written"):
            problems.add(where, f"section {si} kind must be 'objective' or 'written'")
        qs = sec.get("questions")
        if not isinstance(qs, list) or not qs:
            problems.add(where, f"section {si} ({sec.get('id', '?')}) needs a non-empty questions list")
            continue
        for qi, q in enumerate(qs, 1):
            tag = f"{where} section {sec.get('id', si)} q{qi}"
            if not isinstance(q, dict):
                problems.add(tag, "question must be an object")
                continue
            qid = q.get("id")
            if not isinstance(qid, str) or not qid.strip():
                problems.add(tag, "missing id")
            elif qid in seen_qids:
                problems.add(tag, f"duplicate question id {qid!r}")
            else:
                seen_qids.add(qid)
            total_questions += 1
            qtype = q.get("type")
            marks = q.get("marks")
            if not isinstance(marks, int) or marks <= 0:
                problems.add(tag, "marks must be a positive integer")
                marks = 0
            if not isinstance(q.get("prompt"), str) or not q.get("prompt", "").strip():
                problems.add(tag, "missing prompt")
            if qtype == "written":
                if kind != "written":
                    problems.add(tag, "written question must live in a written section")
                written_marks += marks
                if not isinstance(q.get("modelAnswer"), str) or not q.get("modelAnswer", "").strip():
                    problems.add(tag, "written question needs a non-empty modelAnswer")
                mp = q.get("markingPoints")
                if not isinstance(mp, list) or not mp or any(not isinstance(x, str) or not x.strip() for x in mp):
                    problems.add(tag, "written question needs a non-empty markingPoints list")
            else:
                if kind != "objective":
                    problems.add(tag, f"{qtype} question must live in an objective section")
                objective_marks += marks
                if qtype not in ("mcq", "multi", "truefalse", "fill", "output"):
                    problems.add(tag, f"unknown question type {qtype!r}")
                if not isinstance(q.get("explanation"), str) or not q.get("explanation", "").strip():
                    problems.add(tag, "objective question needs an explanation")
                if qtype == "mcq":
                    opts = q.get("options")
                    if not isinstance(opts, list) or len(opts) < 2 or any(not isinstance(o, str) or not o.strip() for o in opts):
                        problems.add(tag, "mcq needs at least 2 non-empty options")
                    elif not isinstance(q.get("answer"), int) or not 0 <= q["answer"] < len(opts):
                        problems.add(tag, "mcq answer must be a valid option index")
                elif qtype == "multi":
                    opts = q.get("options")
                    ans = q.get("answer")
                    if not isinstance(opts, list) or len(opts) < 2 or any(not isinstance(o, str) or not o.strip() for o in opts):
                        problems.add(tag, "multi needs at least 2 non-empty options")
                    elif not isinstance(ans, list) or not ans or any(not isinstance(a, int) or not 0 <= a < len(opts) for a in ans) or len(set(ans)) != len(ans):
                        problems.add(tag, "multi answer must be a non-empty list of unique valid option indices")
                elif qtype == "truefalse":
                    if not isinstance(q.get("answer"), bool):
                        problems.add(tag, "truefalse answer must be true or false")
                elif qtype in ("fill", "output"):
                    acc = q.get("accept")
                    if not isinstance(acc, list) or not acc or any(not isinstance(a, str) or not a for a in acc):
                        problems.add(tag, f"{qtype} needs a non-empty accept list of strings")
                    if "acceptRegex" in q and (not isinstance(q["acceptRegex"], list) or any(not isinstance(r, str) or not r for r in q["acceptRegex"])):
                        problems.add(tag, "acceptRegex must be a list of non-empty regex strings")
    if len(seen_qids) != total_questions:
        problems.add(where, "question ids must be unique across the whole exam")
    if total_questions != 29:
        problems.add(where, f"expected 29 questions (found {total_questions})")
    if objective_marks != 60:
        problems.add(where, f"objective sections must total 60 marks (found {objective_marks})")
    if written_marks != 40:
        problems.add(where, f"written section must total 40 marks (found {written_marks})")
    if PLACEHOLDER_RE.search(json.dumps(meta)):
        problems.add(where, "contains placeholder text")


def collect_capstones_and_exams(problems: Problems):
    capstones: list[dict] = []
    exams: list[dict] = []
    known_modules = {p.parent.name for p in (REPO / "content").glob("*/module.json")}
    cap_dir = REPO / "capstones"
    if cap_dir.is_dir():
        seen_ids: set = set()
        seen_slugs: set[str] = set()
        for cdir in sorted(p for p in cap_dir.iterdir() if p.is_dir()):
            meta_path = cdir / "capstone.json"
            if not meta_path.is_file():
                continue
            meta = load_json(meta_path, problems)
            if meta is None:
                continue
            meta = dict(meta)
            meta.setdefault("slug", cdir.name)
            meta["dir"] = f"capstones/{cdir.name}"
            if meta.get("slug") in seen_slugs:
                problems.add(f"capstones/{cdir.name}/capstone.json", f"duplicate capstone slug {meta.get('slug')!r}")
            seen_slugs.add(meta.get("slug"))
            if meta.get("id") in seen_ids:
                problems.add(f"capstones/{cdir.name}/capstone.json", f"duplicate capstone id {meta.get('id')!r}")
            seen_ids.add(meta.get("id"))
            validate_capstone(cdir, meta, known_modules, problems)
            capstones.append(meta)
    exam_dir = REPO / "assessments"
    if exam_dir.is_dir():
        seen_ids = set()
        seen_slugs = set()
        for edir in sorted(p for p in exam_dir.iterdir() if p.is_dir()):
            meta_path = edir / "exam.json"
            if not meta_path.is_file():
                continue
            meta = load_json(meta_path, problems)
            if meta is None:
                continue
            meta = dict(meta)
            meta.setdefault("slug", edir.name)
            meta["dir"] = f"assessments/{edir.name}"
            if meta.get("slug") in seen_slugs:
                problems.add(f"assessments/{edir.name}/exam.json", f"duplicate exam slug {meta.get('slug')!r}")
            seen_slugs.add(meta.get("slug"))
            if meta.get("id") in seen_ids:
                problems.add(f"assessments/{edir.name}/exam.json", f"duplicate exam id {meta.get('id')!r}")
            seen_ids.add(meta.get("id"))
            validate_exam(edir, meta, known_modules, problems)
            exams.append(meta)
    return capstones, exams


def build():
    problems = Problems()
    modules_raw, _, _ = collect_modules(problems)
    # collect_exercises needs the module metas; pass minimal shape
    ex_list, ex_map = collect_exercises(modules_raw, problems)
    extras, extra_search = collect_extras(problems)
    capstones, exams = collect_capstones_and_exams(problems)

    if problems:
        return None, None, problems

    part_counts = {p["id"]: 0 for p in PARTS}
    modules = []
    search: list[dict] = []
    for m in sorted(modules_raw, key=lambda x: x["meta"]["num"]):
        meta = m["meta"]
        part_counts[meta["part"]] += 1
        modules.append({
            "id": meta["id"], "num": meta["num"], "part": meta["part"], "title": meta["title"],
            "tagline": meta["tagline"], "level": meta["level"], "minutes": meta["minutes"],
            "objectives": meta["objectives"], "prerequisites": meta["prerequisites"],
            "sections": m["sections"],
            "quiz": {"file": f"quizzes/{meta['id']}.json", "count": m["quiz_count"]},
            "exercises": m["exercises"],
        })
        search.extend(m["search"])
    search.extend(extra_search)
    for c in capstones:
        search.append({"k": "capstone", "module": None, "section": None, "title": f"Capstone {c.get('id', '')} — {c.get('title', '')}",
                       "sub": "capstone", "headings": [], "text": str(c.get("summary", ""))[:800], "href": f"#/capstones/{c.get('slug')}"})
    for e in exams:
        search.append({"k": "exam", "module": None, "section": None, "title": f"Final Exam {e.get('id', '')} — {e.get('title', '')}",
                       "sub": "exam", "headings": [], "text": str(e.get("summary", ""))[:800], "href": f"#/exams/{e.get('slug')}"})

    manifest = {
        "site": SITE,
        "parts": PARTS,
        "extras": extras,
        "modules": modules,
        "exercises": ex_map,
        "exerciseOrder": [e["id"] for e in ex_list],
        "capstones": capstones,
        "exams": exams,
        "stats": {
            "modules": len(modules),
            "sections": sum(len(m["sections"]) for m in modules),
            "quizQuestions": sum(m["quiz"]["count"] for m in modules),
            "exercises": len(ex_list),
            "referenceCommands": sum(1 for s in search if s["k"] == "command"),
            "capstones": len(capstones),
            "exams": len(exams),
            "parts": part_counts,
        },
    }
    return manifest, search, problems


def render_js(var: str, data, header_note: str) -> str:
    body = json.dumps(data, ensure_ascii=False, indent=2)
    return (
        "/* Generated by scripts/build_manifest.py — do not edit by hand.\n"
        f"   {header_note} */\n"
        f"window.{var} = {body};\n"
    )


def render_curriculum(manifest: dict) -> str:
    lines = [
        "# Curriculum Map",
        "",
        "> Generated by `scripts/build_manifest.py` from `content/*/module.json`. Do not edit this file",
        "> by hand — edit the module files and run `bash scripts/build-manifest.sh`.",
        "",
        "## Overview",
        "",
        "| Part | Title | Modules | Focus |",
        "|---|---|---:|---|",
    ]
    for part in manifest["parts"]:
        n = manifest["stats"]["parts"].get(part["id"], 0)
        focus = part["tagline"] if part["id"] in ("A", "B", "C") else f"{len(manifest['capstones'])} capstones · {len(manifest['exams'])} final exams"
        lines.append(f"| {part['id']} | {part['title']} | {n} | {focus} |")
    st = manifest["stats"]
    lines += [
        "",
        f"**Totals:** {st['modules']} modules · {st['sections']} lesson sections · {st['quizQuestions']} quiz questions · "
        f"{st['exercises']} exercises · {st['referenceCommands']} reference commands · {st['capstones']} capstones · {st['exams']} final exams.",
        "",
    ]
    for part in manifest["parts"]:
        if part["id"] == "D":
            continue
        mods = [m for m in manifest["modules"] if m["part"] == part["id"]]
        lines += [f"## Part {part['id']} — {part['title']} ({part['range']})", "", part["tagline"], ""]
        if not mods:
            lines += ["_No modules published yet._", ""]
            continue
        for m in mods:
            lines += [
                f"### {m['num']:02d} · {m['title']}",
                "",
                f"`{m['id']}` · {m['level']} · about {m['minutes']} minutes",
                "",
                m["tagline"],
                "",
                "**You will be able to:**",
                "",
            ]
            lines += [f"- {o}" for o in m["objectives"]]
            lines += ["", "**Lesson sections:**", ""]
            lines += [f"{s['num']}. [{s['title']}](../{s['file']})" for s in m["sections"]]
            exs = [manifest["exercises"][e] for e in m["exercises"]]
            ex_txt = " · ".join(f"{e['slug']} {e['difficulty']}" for e in exs) if exs else "none yet"
            pre = ", ".join(f"`{p}`" for p in m["prerequisites"]) if m["prerequisites"] else "none"
            lines += [
                "",
                f"**Practice:** {m['quiz']['count']} quiz questions · {len(exs)} exercises ({ex_txt}).",
                f"**Prerequisites:** {pre}.",
                "",
            ]
    if manifest["capstones"] or manifest["exams"]:
        lines += ["## Part D — Capstones & Final Exams", ""]
        for c in manifest["capstones"]:
            lines.append(f"- **Capstone {c.get('id', '')} — {c.get('title', '')}**: {c.get('summary', '')}")
        for e in manifest["exams"]:
            lines.append(f"- **Final Exam {e.get('id', '')} — {e.get('title', '')}**: {e.get('summary', '')}")
        lines.append("")
    return "\n".join(lines)


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="fail if generated files are stale")
    args = ap.parse_args(argv)

    manifest, search, problems = build()
    if problems:
        print("build-manifest: validation failed:", file=sys.stderr)
        for p in problems.items:
            print(f"  - {p}", file=sys.stderr)
        return 1

    outputs = {
        REPO / "app/manifest.js": render_js("LAB_MANIFEST", manifest, "Manifest of modules, lessons, quizzes, exercises and extras."),
        REPO / "app/search-index.js": render_js("LAB_SEARCH_INDEX", search, "Client-side search index: lessons, quiz questions, commands, pages."),
        REPO / "docs/CURRICULUM.md": render_curriculum(manifest),
    }
    stale = [p for p, text in outputs.items() if not p.is_file() or p.read_text(encoding="utf-8") != text]
    if args.check:
        if stale:
            print("build-manifest: generated files are stale; run: bash scripts/build-manifest.sh", file=sys.stderr)
            for p in stale:
                print(f"  - {p.relative_to(REPO)}", file=sys.stderr)
            return 1
        print("build-manifest: up to date")
        return 0
    for p, text in outputs.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")
    st = manifest["stats"]
    print(f"build-manifest: {st['modules']} modules, {st['sections']} sections, {st['quizQuestions']} quiz questions, "
          f"{st['exercises']} exercises, {st['capstones']} capstones, {st['exams']} exams")
    print("build-manifest: wrote app/manifest.js, app/search-index.js, docs/CURRICULUM.md")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
