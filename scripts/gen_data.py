#!/usr/bin/env python3
"""Deterministic fake-data generator for Unix & Bash Lab.

Every byte produced by this script is fixed: fixed random seeds, fixed
timestamps and fixed file modification times. Running it twice produces
identical output.

Usage:
    python3 scripts/gen_data.py [--out DIR]     # default: data/
    python3 scripts/gen_data.py --list          # list files it would write

All addresses use the RFC 5737 documentation ranges (192.0.2.0/24,
198.51.100.0/24, 203.0.113.0/24) and example.com names. No real host,
person or network is represented. Stdlib only.
"""

from __future__ import annotations

import argparse
import os
import random
import struct
import sys
import zlib
from datetime import datetime, timedelta, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DEFAULT_OUT = REPO / "data"

# 2026-12-19T09:00:00Z — every generated file gets this mtime.
BASE_MTIME = 1797670800


class Data:
    def __init__(self, out: Path) -> None:
        self.out = out
        self.files: list[str] = []

    def write(self, rel: str, content: str | bytes, mode: int = 0o644) -> None:
        path = self.out / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        data = content.encode("utf-8") if isinstance(content, str) else content
        path.write_bytes(data)
        os.chmod(path, mode)
        os.utime(path, (BASE_MTIME, BASE_MTIME))
        self.files.append(rel)

    def chmod(self, rel: str, mode: int) -> None:
        os.chmod(self.out / rel, mode)

    def rmtree(self, rel: str) -> None:
        import shutil

        shutil.rmtree(self.out / rel, ignore_errors=True)

    def finish_dirs(self) -> None:
        for dirpath, dirnames, _filenames in os.walk(self.out, topdown=False):
            for name in dirnames:
                p = Path(dirpath) / name
                os.utime(p, (BASE_MTIME, BASE_MTIME))
        os.utime(self.out, (BASE_MTIME, BASE_MTIME))


# --------------------------------------------------------------------------
# Individual datasets
# --------------------------------------------------------------------------

def gen_access_log(d: Data) -> None:
    rng = random.Random(101)
    # IP -> relative weight (weighted choice makes the heavy hitters stable)
    ip_weights = {
        "203.0.113.45": 190,
        "198.51.100.77": 150,
        "192.0.2.10": 135,
        "192.0.2.23": 90,
        "203.0.113.18": 82,
        "198.51.100.40": 71,
        "192.0.2.31": 64,
        "203.0.113.52": 58,
        "198.51.100.12": 52,
        "192.0.2.14": 47,
        "203.0.113.9": 43,
        "198.51.100.23": 39,
        "192.0.2.88": 35,
        "203.0.113.61": 32,
        "198.51.100.55": 29,
        "192.0.2.41": 27,
        "203.0.113.30": 25,
        "198.51.100.31": 23,
        "192.0.2.67": 21,
        "203.0.113.77": 19,
        "198.51.100.90": 18,
        "192.0.2.5": 16,
        "203.0.113.101": 15,
        "198.51.100.8": 14,
        "192.0.2.120": 13,
        "203.0.113.66": 12,
        "198.51.100.71": 11,
        "192.0.2.150": 10,
        "203.0.113.88": 9,
        "198.51.100.99": 8,
    }
    ips = list(ip_weights)
    weights = list(ip_weights.values())

    # path, weight, allowed methods, status weights
    pages = [
        ("/", 14, "GET", (200, 90, 304, 10)),
        ("/index.html", 11, "GET", (200, 88, 304, 12)),
        ("/about", 6, "GET", (200, 100)),
        ("/courses", 7, "GET", (200, 94, 304, 6)),
        ("/courses/unix", 6, "GET", (200, 100)),
        ("/courses/bash", 6, "GET", (200, 100)),
        ("/notes", 4, "GET", (200, 100)),
        ("/login", 5, "GET|POST", (200, 80, 302, 20)),
        ("/logout", 2, "GET", (302, 100)),
        ("/search?q=regex", 3, "GET", (200, 100)),
        ("/search?q=awk", 3, "GET", (200, 100)),
        ("/search?q=sed", 2, "GET", (200, 100)),
        ("/api/v1/status", 4, "GET", (200, 95, 500, 5)),
        ("/api/v1/students", 5, "GET", (200, 92, 500, 8)),
        ("/static/app.css", 8, "GET", (200, 82, 304, 18)),
        ("/static/app.js", 8, "GET", (200, 80, 304, 20)),
        ("/images/logo.png", 9, "GET", (200, 70, 304, 30)),
        ("/downloads/notes.pdf", 3, "GET", (200, 96, 304, 4)),
        ("/submit", 2, "POST", (302, 100)),
        ("/contact", 2, "GET", (200, 100)),
        ("/admin", 3, "GET", (403, 60, 200, 40)),
        ("/old-page", 2, "GET", (301, 100)),
        ("/missing", 2, "GET", (404, 100)),
        ("/favicon.ico", 3, "GET", (200, 40, 404, 60)),
    ]
    page_names = [p[0] for p in pages]
    page_w = [p[1] for p in pages]

    scanner_paths = ["/admin", "/wp-login.php", "/.env", "/missing", "/old-page", "/api/v1/students"]
    scanner_w = [15, 15, 10, 25, 10, 25]

    uas = [
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Firefox/133.0",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Safari/605.1.15",
        "Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0",
        "curl/8.11.1",
        "Mozilla/5.0 (compatible; LabBot/1.0; +http://example.com/bot)",
    ]
    ua_w = [40, 18, 12, 14, 9, 7]
    refs = ["-", "-", "-", "-", "-", "http://example.com/", "http://example.com/courses"]

    def pick_status(sw: tuple[int, ...]) -> int:
        choices = sw[0::2]
        w = sw[1::2]
        return rng.choices(choices, weights=w, k=1)[0]

    def status_for(ip: str, path: str, status: int) -> int:
        if ip == "198.51.100.77":
            if path in ("/admin", "/.env", "/wp-login.php"):
                return rng.choices([403, 404, 200], weights=[55, 35, 10], k=1)[0]
            if path in ("/missing", "/old-page"):
                return rng.choices([404, 301], weights=[80, 20], k=1)[0]
        return status

    ts = datetime(2026, 12, 19, 0, 0, 0, tzinfo=timezone.utc)
    lines: list[str] = []
    for _ in range(5000):
        ts += timedelta(seconds=rng.randint(1, 28))
        ip = rng.choices(ips, weights=weights, k=1)[0]
        if ip == "198.51.100.77":
            path = rng.choices(scanner_paths, weights=scanner_w, k=1)[0]
            if path == "/wp-login.php":
                method, base_status, size = "POST", 404, 153
            elif path == "/.env":
                method, base_status, size = "GET", 404, 153
            else:
                idx = page_names.index(path)
                method = "GET"
                base_status = 200 if path == "/api/v1/students" else pick_status(pages[idx][3])
                size = 0
            status = status_for(ip, path, base_status)
            if status == 200 and path == "/admin":
                size = 2480
            size = rng.randint(180, 900) if status in (403, 404) else size
        else:
            idx = rng.choices(range(len(pages)), weights=page_w, k=1)[0]
            path, _w, methods, sw = pages[idx]
            method = methods if "|" not in methods else rng.choice(methods.split("|"))
            status = pick_status(sw)
            if path == "/login":
                method = "POST" if status == 302 or rng.random() < 0.35 else "GET"
            if status == 304:
                size = 0
            elif status in (301, 302):
                size = rng.choice([0, 153, 174, 192])
            elif status == 500:
                size = rng.randint(200, 600)
            else:
                size = rng.randint(180, 18000)
        ref = rng.choice(refs)
        ua = rng.choices(uas, weights=ua_w, k=1)[0]
        stamp = ts.strftime("%d/%b/%Y:%H:%M:%S +0000")
        lines.append(f'{ip} - - [{stamp}] "{method} {path} HTTP/1.1" {status} {size} "{ref}" "{ua}"')
    d.write("access.log", "\n".join(lines) + "\n")


def gen_auth_log(d: Data) -> None:
    rng = random.Random(202)
    host = "lab-server"
    t0 = datetime(2026, 12, 19, 2, 55, 0)
    events: list[tuple[datetime, str]] = []

    def add(dt: datetime, msg: str) -> None:
        events.append((dt, f"{dt.strftime('%b %d %H:%M:%S')} {host} {msg}"))

    pid = 2200

    def next_pid() -> int:
        nonlocal pid
        pid += rng.randint(1, 7)
        return pid

    # (ip, user, failures, invalid_user_flag, start minute offset)
    attackers = [
        ("203.0.113.9", "root", 8, False, 19),
        ("203.0.113.9", "admin", 4, True, 21),
        ("203.0.113.9", "oracle", 2, True, 24),
        ("198.51.100.23", "admin", 6, True, 31),
        ("198.51.100.23", "root", 3, False, 33),
        ("192.0.2.99", "test", 4, True, 41),
        ("198.51.100.31", "oracle", 3, True, 44),
        ("192.0.2.55", "pi", 2, True, 47),
        ("203.0.113.77", "ubuntu", 2, True, 50),
        ("198.51.100.64", "root", 1, False, 52),
        ("192.0.2.140", "guest", 1, True, 54),
        ("203.0.113.150", "postgres", 1, True, 56),
    ]
    for ip, user, count, invalid, minute in attackers:
        for n in range(count):
            dt = t0 + timedelta(minutes=minute, seconds=n * 11 + rng.randint(0, 4))
            port = rng.randint(40000, 60000)
            p = next_pid()
            if invalid:
                add(dt, f"sshd[{p}]: Invalid user {user} from {ip} port {port}")
                add(dt + timedelta(seconds=1), f"sshd[{p}]: Failed password for invalid user {user} from {ip} port {port} ssh2")
            else:
                add(dt + timedelta(seconds=1), f"sshd[{p}]: Failed password for {user} from {ip} port {port} ssh2")
            if n % 3 == 2:
                add(dt + timedelta(seconds=31), f"sshd[{p}]: Connection closed by authenticating user {user} {ip} port {port} [preauth]")

    # Legitimate logins
    good = [
        ("amit", "192.0.2.14", "password", 8, 30),
        ("neha", "192.0.2.22", "publickey", 9, 5),
        ("priya", "198.51.100.40", "password", 9, 42),
        ("amit", "192.0.2.14", "publickey", 11, 15),
        ("rahul", "192.0.2.31", "password", 12, 50),
        ("neha", "192.0.2.22", "publickey", 14, 2),
        ("deploy", "192.0.2.10", "publickey", 15, 20),
        ("priya", "198.51.100.40", "publickey", 17, 33),
        ("amit", "192.0.2.14", "password", 18, 27),
        ("riy", "192.0.2.36", "password", 19, 8),
    ]
    for user, ip, method, minute, second in good:
        dt = t0 + timedelta(minutes=minute, seconds=second)
        p = next_pid()
        port = rng.randint(40000, 60000)
        add(dt, f"sshd[{p}]: Accepted {method} for {user} from {ip} port {port} ssh2")
        if method == "publickey":
            add(dt - timedelta(seconds=2), f"sshd[{p}]: Connection from {ip} port {port} on 192.0.2.5 port 22")
        add(dt + timedelta(seconds=1), f"sshd[{p}]: pam_unix(sshd:session): session opened for user {user}(uid=100{len(user) % 7}) by (uid=0)")

    # A few system lines for realism
    add(t0 + timedelta(minutes=16, seconds=12), "sshd[2299]: Received signal 15; terminating.")
    add(t0 + timedelta(minutes=16, seconds=13), "systemd[1]: Started OpenBSD Secure Shell server.")
    add(t0 + timedelta(minutes=20, seconds=4), "sudo:    amit : TTY=pts/0 ; PWD=/home/amit ; USER=root ; COMMAND=/usr/bin/systemctl restart ssh")
    add(t0 + timedelta(minutes=26, seconds=40), "CRON[2410]: (root) CMD (/usr/local/bin/health-check.sh)")
    add(t0 + timedelta(minutes=37, seconds=2), "sshd[2461]: Server listening on 0.0.0.0 port 22.")

    events.sort(key=lambda e: e[0])
    d.write("auth.log", "\n".join(msg for _dt, msg in events) + "\n")


def gen_app_log(d: Data) -> None:
    rng = random.Random(303)
    levels = ["INFO", "DEBUG", "WARN", "ERROR"]
    weights = [70, 12, 12, 6]
    messages = {
        "INFO": [
            "api: GET /api/v1/status 200 {ms}ms",
            "api: GET /api/v1/students 200 {ms}ms",
            "auth: user {user} logged in",
            "worker: job {job} finished in {ms}ms",
            "cache: refreshed course catalogue",
        ],
        "DEBUG": [
            "db: query took {ms}ms rows={rows}",
            "cache: lookup key=course:{job} hit=true",
            "http: connection kept alive {ms}ms",
        ],
        "WARN": [
            "db: slow query took {ms}ms rows={rows}",
            "cache: miss for key=course:{job}",
            "http: request took {ms}ms (threshold 200ms)",
        ],
        "ERROR": [
            "worker: job {job} failed: timeout after {ms}ms",
            "db: connection reset while running query {job}",
            "mail: could not send receipt for order {job}",
        ],
    }
    users = ["amit", "neha", "priya", "rahul", "riy", "deploy"]
    ts = datetime(2026, 12, 19, 10, 0, 0, tzinfo=timezone.utc)
    lines = []
    for _ in range(300):
        ts += timedelta(seconds=rng.randint(1, 19), milliseconds=rng.randint(0, 999))
        level = rng.choices(levels, weights=weights, k=1)[0]
        msg = rng.choice(messages[level])
        msg = msg.format(ms=rng.randint(3, 480), rows=rng.randint(1, 2500), user=rng.choice(users), job=rng.randint(1000, 1099))
        lines.append(f"{ts.strftime('%Y-%m-%dT%H:%M:%S')}.{ts.microsecond // 1000:03d}Z [{level}] {msg}")
    d.write("app.log", "\n".join(lines) + "\n")


def gen_big_log(d: Data) -> None:
    rng = random.Random(404)
    ts = datetime(2026, 12, 19, 0, 0, 0, tzinfo=timezone.utc)
    statuses = ["ok", "retry", "fail", "timeout"]
    sw = [85, 8, 5, 2]
    lines = []
    for i in range(12000):
        ts += timedelta(seconds=rng.randint(1, 9))
        worker = f"worker-{rng.randint(1, 6):02d}"
        job = 1000 + i
        status = rng.choices(statuses, weights=sw, k=1)[0]
        if status == "ok":
            dur = rng.randint(20, 380)
        elif status == "retry":
            dur = rng.randint(150, 900)
        elif status == "fail":
            dur = rng.randint(5, 120)
        else:
            dur = 30000
        lines.append(f"{ts.strftime('%Y-%m-%dT%H:%M:%SZ')} {worker} job={job} status={status} duration_ms={dur}")
    d.write("big.log", "\n".join(lines) + "\n")


def gen_students(d: Data) -> None:
    rows = [
        (101, "Amit", "CSE", 85),
        (102, "Neha", "IT", 92),
        (103, "Rahul", "CSE", 74),
        (104, "Priya", "IT", 88),
        (105, "Ankit", "ECE", 79),
        (106, "Riya", "CSE", 91),
    ]
    d.write("students.txt", "".join(f"{name} {branch} {marks}\n" for _r, name, branch, marks in rows))
    csv_lines = ["Roll,Name,Branch,Marks"] + [f"{r},{n},{b},{m}" for r, n, b, m in rows]
    d.write("students.csv", "\n".join(csv_lines) + "\n")


def gen_employees_and_sales(d: Data) -> None:
    employees = (
        "id,name,department,salary,start_date\n"
        "1,Amit Sharma,Engineering,65000,2021-04-12\n"
        '2,"Doe, Jane",Marketing,58000,2020-11-03\n'
        "3, Ravi Kumar ,Engineering,72000,2019-06-17\n"
        "4,Priya Nair,Finance,61000,2022-01-10\n"
        "5,Neha Gupta,Engineering,68000,2018-09-24\n"
        "\n"
        "6,Rahul Verma,Support,42000,2023-02-01\n"
        '7,"Singh, Ankit",Engineering,75000,2017-05-30\n'
        "8,Riya Kapoor,HR,47000,2021-08-19\n"
        "9,John Mathew,Finance,55000,2022-07-07\n"
        "10,Kavya Iyer,Marketing,52000,2019-12-01\n"
        "11,Aditya Rao,Engineering,69500,2020-03-15\n"
        "12,Sara Khan,Support,43500,2023-06-05\n"
        '13,"D\'Souza, Maria",HR,49000,2020-10-22\n'
        "14,Vikram Joshi,Engineering,81000,2016-02-11\n"
        "15,Ananya Bose,Finance,59000,2022-09-19\n"
    )
    d.write("employees.csv", employees)

    rng = random.Random(505)
    products = {
        "Notebook": 120,
        "Pen Set": 45,
        "Backpack": 1500,
        "Water Bottle": 350,
        "Planner": 275,
    }
    regions = ["North", "South", "East", "West"]
    lines = ["order_id,date,region,product,units,unit_price"]
    day = datetime(2026, 11, 2)
    for i in range(1, 41):
        day += timedelta(days=rng.randint(0, 2))
        product = rng.choice(list(products))
        region = rng.choice(regions)
        units = rng.randint(1, 12)
        price = products[product] + rng.choice([0, 0, 0, 10, 25])
        lines.append(f"SO-{1000 + i},{day.strftime('%Y-%m-%d')},{region},{product},{units},{price}")
    d.write("sales.csv", "\n".join(lines) + "\n")


def gen_json(d: Data) -> None:
    servers = [
        {"name": "web-01", "env": "prod", "ip": "192.0.2.10", "cpu": 0.42, "mem": 0.61, "status": "online", "services": ["nginx", "app"], "tags": ["web", "primary"]},
        {"name": "web-02", "env": "prod", "ip": "192.0.2.11", "cpu": 0.37, "mem": 0.58, "status": "online", "services": ["nginx", "app"], "tags": ["web"]},
        {"name": "db-01", "env": "prod", "ip": "192.0.2.20", "cpu": 0.66, "mem": 0.81, "status": "online", "services": ["postgres"], "tags": ["db", "primary"]},
        {"name": "db-02", "env": "prod", "ip": "192.0.2.21", "cpu": 0.91, "mem": 0.94, "status": "degraded", "services": ["postgres"], "tags": ["db", "replica"]},
        {"name": "cache-01", "env": "prod", "ip": "192.0.2.30", "cpu": 0.18, "mem": 0.72, "status": "online", "services": ["redis"], "tags": ["cache"]},
        {"name": "worker-01", "env": "prod", "ip": "192.0.2.41", "cpu": 0.55, "mem": 0.49, "status": "online", "services": ["worker"], "tags": ["jobs"]},
        {"name": "worker-02", "env": "prod", "ip": "192.0.2.42", "cpu": 0.12, "mem": 0.22, "status": "offline", "services": ["worker"], "tags": ["jobs"]},
        {"name": "staging-01", "env": "staging", "ip": "198.51.100.10", "cpu": 0.32, "mem": 0.45, "status": "online", "services": ["nginx", "app"], "tags": ["staging"]},
        {"name": "backup-01", "env": "prod", "ip": "203.0.113.5", "cpu": 0.08, "mem": 0.31, "status": "online", "services": ["borg"], "tags": ["backup"]},
        {"name": "dev-01", "env": "dev", "ip": "198.51.100.21", "cpu": 0.24, "mem": 0.52, "status": "online", "services": ["nginx", "app", "postgres"], "tags": ["dev"]},
    ]
    import json

    d.write("servers.json", json.dumps(servers, indent=2) + "\n")

    rng = random.Random(606)
    users = ["amit", "neha", "priya", "rahul", "riy", "deploy"]
    actions = [("login", 200, 140), ("view_course", 180, 90), ("submit_exercise", 60, 240), ("logout", 40, 60), ("download_notes", 25, 420)]
    ts = datetime(2026, 12, 19, 9, 0, 0, tzinfo=timezone.utc)
    out = []
    for _ in range(60):
        ts += timedelta(seconds=rng.randint(5, 240))
        action, weight, base_ms = rng.choices(actions, weights=[a[1] for a in actions], k=1)[0]
        rec = {
            "ts": ts.strftime("%Y-%m-%dT%H:%M:%SZ"),
            "user": rng.choice(users),
            "action": action,
            "ok": rng.random() > 0.12,
            "ms": max(5, base_ms + rng.randint(-50, 300)),
        }
        if action == "view_course":
            rec["course"] = rng.choice(["unix", "bash", "c"])
        if rng.random() < 0.3:
            rec["ip"] = rng.choice(["192.0.2.14", "192.0.2.22", "198.51.100.40", "192.0.2.31"])
        out.append(json.dumps(rec, separators=(", ", ": ")))
    d.write("events.jsonl", "\n".join(out) + "\n")


def gen_text(d: Data) -> None:
    d.write("text/hello.txt", "Hello, World!\nUnix is powerful.\nBash is fun.\n")
    fruits = ["apple", "banana", "cherry", "date", "elderberry", "fig", "grape"]
    d.write("text/fruits.txt", "\n".join(fruits) + "\n")
    names = ["Amit", "Neha", "Rahul", "Priya", "Ankit", "Riya", "Vikram", "Sara", "Kavya", "Aditya", "Ananya", "John", "Maria", "Meera", "Karan"]
    d.write("text/names.txt", "\n".join(names) + "\n")
    words = [
        "shell", "script", "pipe", "unix", "bash", "grep", "sed", "awk", "shell", "pipe",
        "find", "bash", "shell", "sort", "uniq", "cut", "tr", "sed", "bash", "grep",
        "script", "loop", "while", "for", "unix", "shell", "script", "pipe", "grep", "sed",
    ]
    d.write("text/words.txt", "\n".join(words) + "\n")
    report = (
        "The   quick brown fox jumps over the lazy dog.  \n"
        "Unix  is  powerful.\n"
        "teh shell is a  command interpreter. \n"
        "Bash is fun.\n"
        "This line should be removed.\n"
        "In the beginning there was the command line.\n"
        "Unix is powerful.\n"
    )
    d.write("text/report.txt", report)


def gen_fakefs(d: Data) -> None:
    files: list[tuple[str, str, int]] = [
        ("fakefs/README.md", "# Fake project tree\n\nA small, safe playground for find and globbing practice.\n", 0o644),
        ("fakefs/docs/guide.md", "# Guide\n\nRead the manual.\n", 0o644),
        ("fakefs/docs/notes.txt", "Remember to back up.\n", 0o644),
        ("fakefs/docs/archive/old.txt", "Old notes from 2025.\n", 0o644),
        ("fakefs/docs/archive/older.txt", "Even older notes.\n", 0o644),
        ("fakefs/logs/app1.log", "2026-12-19T08:00:00Z [INFO] started\n2026-12-19T08:00:05Z [INFO] ready\n", 0o644),
        ("fakefs/logs/app2.log", "2026-12-19T08:01:00Z [INFO] started\n2026-12-19T08:01:09Z [WARN] slow request\n", 0o644),
        ("fakefs/logs/error.log", "2026-12-19T08:02:00Z [ERROR] disk full\n2026-12-19T08:02:04Z [ERROR] write failed\n2026-12-19T08:02:10Z [ERROR] giving up\n", 0o644),
        ("fakefs/logs/run.log", "run 1 ok\nrun 2 ok\nrun 3 ok\n", 0o644),
        ("fakefs/projects/alpha/README.md", "# Alpha\n\nA tiny demo project.\n", 0o644),
        ("fakefs/projects/alpha/Makefile", "all:\n\tgcc -Wall -o hello main.c\n", 0o644),
        ("fakefs/projects/alpha/main.c", '#include <stdio.h>\n\nint main(void) {\n    puts("hello");\n    return 0;\n}\n', 0o644),
        ("fakefs/projects/alpha/src/util.c", "int add(int a, int b) { return a + b; }\n", 0o644),
        ("fakefs/projects/alpha/src/parse.c", "int parse(const char *s) { return s && *s; }\n", 0o644),
        ("fakefs/projects/alpha/include/util.h", "int add(int a, int b);\n", 0o644),
        ("fakefs/projects/beta/README.md", "# Beta\n\nNothing to see yet.\n", 0o644),
        ("fakefs/scripts/backup.sh", "#!/usr/bin/env bash\necho 'backing up (simulation only)'\n", 0o755),
        ("fakefs/scripts/hello.sh", "#!/usr/bin/env bash\necho 'hello from fakefs'\n", 0o755),
        ("fakefs/scripts/deploy.sh", "#!/usr/bin/env bash\necho 'deploying (not really)'\n", 0o755),
        ("fakefs/scripts/lib.sh", "# helper library, not executable\nsay() { echo \"$*\"; }\n", 0o644),
        ("fakefs/tmp/scratch.tmp", "scratch\n", 0o644),
        ("fakefs/tmp/cache/a.tmp", "cache a\n", 0o644),
        ("fakefs/tmp/cache/b.tmp", "cache b\n", 0o644),
    ]
    for rel, content, mode in files:
        d.write(rel, content, mode=mode)
    for empty_dir in ("fakefs/empty-dir", "fakefs/tmp/cache/empty"):
        (d.out / empty_dir).mkdir(parents=True, exist_ok=True)


def gen_names(d: Data) -> None:
    files = {
        "names/report final.txt": "final report\n",
        "names/report final v2.txt": "final report, version 2\n",
        "names/notes (draft).md": "# draft notes\n",
        "names/photo 2026-01-01.jpg": "not really a jpeg\n",
        "names/it's.txt": "apostrophe file\n",
        "names/UPPER.TXT": "upper case name\n",
        "names/mixed Case.Txt": "mixed case name\n",
        "names/file1.txt": "one\n",
        "names/file2.txt": "two\n",
        "names/file10.txt": "ten\n",
        "names/a b  c.txt": "two spaces between b and c\n",
        "names/weird#file.txt": "hash in the name\n",
        "names/résumé.txt": "accented name\n",
        "names/café.md": "# café\n",
        "names/.hidden": "a dotfile\n",
        "names/README": "no extension here\n",
        "names/data.csv": "a,b\n1,2\n",
        "names/data.json": "{\"a\": 1}\n",
        "names/backup.tar.gz": "not really a tarball\n",
        "names/old reports/2025/q1.txt": "q1 report\n",
        "names/old reports/2025/q2.txt": "q2 report\n",
    }
    for rel, content in files.items():
        d.write(rel, content)


def gen_crlf(d: Data) -> None:
    notes = "Line one.\r\nLine two.\r\nLine three.\r\n"
    d.write("crlf/crlf-notes.txt", notes.encode("utf-8"))
    mixed = "first line (LF)\nsecond line (CRLF)\r\nthird line (LF)\nfourth line (CRLF)\r\n"
    d.write("crlf/mixed.txt", mixed.encode("utf-8"))
    emp = (d.out / "employees.csv").read_bytes()
    d.write("crlf/employees-crlf.csv", emp.replace(b"\n", b"\r\n"))
    d.write("crlf/columns.txt", "name,age\r\namit, 21\r\nneha, 22\r\n")


def gen_empty_and_binary(d: Data) -> None:
    d.write("empty/empty-file.txt", "")
    d.write("empty/blank-lines.txt", "\n\n   \n\n")
    d.write("empty/spaces.txt", "   \n\t\n")
    for empty_dir in ("empty/dir1", "empty/dir2/nested"):
        (d.out / empty_dir).mkdir(parents=True, exist_ok=True)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(b"\x00\x4a\xde\x80", 9))
        + chunk(b"IEND", b"")
    )
    d.write("binary/tiny.png", png)
    d.write("binary/blob.bin", b"LABBIN\x00" + bytes(range(256)) + b"\n")
    d.write("binary/magic.dat", b"LAB-DATA-V1\n" + b"0123456789abcdef" * 8 + b"\n")


def gen_backup_src(d: Data) -> None:
    files = {
        "backup-src/docs/handbook.md": "# Lab handbook\n\nKeep backups. Test restores.\n",
        "backup-src/docs/policy.txt": "Backups run nightly at 02:00.\nKeep 7 daily copies.\n",
        "backup-src/config/app.conf": "port=8080\nmode=production\n",
        "backup-src/config/db.conf": "host=192.0.2.20\nport=5432\n",
        "backup-src/db/students.sql": "CREATE TABLE students (roll INT, name TEXT);\n",
        "backup-src/db/schema.sql": "CREATE TABLE courses (id INT, title TEXT);\n",
        "backup-src/cache/thumb1.tmp": "junk\n",
        "backup-src/cache/thumb2.tmp": "more junk\n",
    }
    for rel, content in files.items():
        d.write(rel, content)


def gen_health(d: Data) -> None:
    d.write(
        "health/proc/meminfo",
        "MemTotal:        8000000 kB\n"
        "MemFree:         1200000 kB\n"
        "MemAvailable:    2800000 kB\n"
        "Buffers:          200000 kB\n"
        "Cached:          1400000 kB\n"
        "SwapTotal:       2000000 kB\n"
        "SwapFree:        1800000 kB\n",
    )
    d.write("health/proc/loadavg", "0.42 0.38 0.31 2/312 4567\n")
    d.write("health/proc/uptime", "432100.55 987654.32\n")
    d.write(
        "health/disk-usage.txt",
        "Filesystem     1024-blocks     Used Available Capacity Mounted on\n"
        "/dev/sda1         50000000 42500000   7500000      85% /\n"
        "tmpfs              2048000   102400   1945600       5% /run\n"
        "/dev/sdb1        100000000 61000000  39000000      62% /data\n",
    )
    d.write("health/services.txt", "nginx online\napp online\npostgres online\nredis online\nworker degraded\n")


def gen_todo(d: Data) -> None:
    d.write(
        "todo/initial-todos.txt",
        "1|2026-12-20|Buy groceries|open\n"
        "2|2026-12-21|Finish awk exercises|open\n"
        "3|2026-12-18|Submit lab record|done\n"
        "4|2026-12-22|Call the bank|open\n",
    )


def gen_compare(d: Data) -> None:
    d.write("compare/a.txt", "apple\nbanana\ncherry\ndate\n")
    d.write("compare/b.txt", "apple\nblueberry\ncherry\nelderberry\n")
    d.write("compare/comm-a.txt", "amit\nneha\npriya\nrahul\nriya\n")
    d.write("compare/comm-b.txt", "amit\nankit\nneha\nriya\nvikram\n")
    d.write("compare/teams-a.txt", "amit\nneha\npriya\nrahul\nriya\n")
    d.write("compare/teams-b.txt", "amit\nankit\nneha\nriya\nvikram\n")


def gen_regex(d: Data) -> None:
    d.write(
        "regex/domains.txt",
        "example.com\n"
        "mail.example.org\n"
        "not a domain\n"
        "sub.domain.example.net\n"
        "http://example.com/path\n"
        "-bad.example.com\n"
        "example..com\n"
        "LAB.EXAMPLE.COM\n"
        "192.0.2.10\n"
        "lab-bash.example.io\n"
        "my_site.example.com\n"
        "example.c\n"
        "a.b\n"
        "this is not one\n"
        "good.example.edu\n",
    )
    d.write(
        "regex/ips.txt",
        "192.0.2.10\n"
        "203.0.113.45\n"
        "192.0.2.256\n"
        "198.51.100\n"
        "203.0.113.7.9\n"
        "abc.def.ghi.jkl\n"
        " 192.0.2.99\n"
        "198.51.100.23\n"
        "198.51.100.23 extra\n"
        "203.0.113.0\n"
        "0.0.0.0\n"
        "255.255.255.255\n"
        "256.1.1.1\n"
        "192.0.2.1.\n"
        "203.0.113.200\n"
        "192.0.2.1a\n"
        "1.2.3.4.5\n"
        "198.51.100.40\n",
    )
    d.write(
        "regex/emails.txt",
        "amit@example.com\n"
        "not-an-email\n"
        "neha.sharma@mail.example.org\n"
        "priya@example\n"
        "@example.com\n"
        "rahul@example..com\n"
        "riya+lab@example.net\n"
        "bad address@example.com\n"
        "admin@192.0.2.10\n"
        "deploy_user@sub.example.co.in\n"
        "trailing@example.com.\n"
        "UPPER@EXAMPLE.COM\n",
    )
    d.write(
        "regex/urls.txt",
        "http://example.com/\n"
        "https://example.com/courses/unix\n"
        "https://sub.example.org:8443/path?q=bash&lang=en\n"
        "ftp://example.com/file.txt\n"
        "example.com/no-scheme\n"
        "https://EXAMPLE.com/CAPS\n"
        "http://192.0.2.10/status\n"
        "https://example.com/a/b/c.html#section-2\n",
    )


def generate(out: Path, clean: bool = True) -> list[str]:
    d = Data(out)
    out.mkdir(parents=True, exist_ok=True)
    if clean:
        # Remove a previous generation so stale files cannot survive.
        for entry in list(out.iterdir()):
            if entry.is_dir():
                d.rmtree(entry.name)
            else:
                entry.unlink()
    gen_access_log(d)
    gen_auth_log(d)
    gen_app_log(d)
    gen_big_log(d)
    gen_students(d)
    gen_employees_and_sales(d)
    gen_json(d)
    gen_text(d)
    gen_fakefs(d)
    gen_names(d)
    gen_crlf(d)
    gen_empty_and_binary(d)
    gen_backup_src(d)
    gen_health(d)
    gen_todo(d)
    gen_compare(d)
    gen_regex(d)
    d.finish_dirs()
    return sorted(d.files)


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description="Generate deterministic fake data for Unix & Bash Lab.")
    ap.add_argument("--out", default=str(DEFAULT_OUT), help="output directory (default: data/)")
    ap.add_argument("--list", action="store_true", help="list generated files and exit")
    args = ap.parse_args(argv)
    out = Path(args.out).resolve()
    if args.list:
        # Dry list: generate into a temporary directory beside the target.
        import tempfile

        with tempfile.TemporaryDirectory(prefix="gen_data_list_") as tmp:
            rels = generate(Path(tmp), clean=False)
        for rel in rels:
            print(rel)
        return 0
    rels = generate(out, clean=True)
    total = sum((out / rel).stat().st_size for rel in rels)
    print(f"generate-data: wrote {len(rels)} files ({total / 1024:.1f} KiB) to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
