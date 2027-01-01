#!/usr/bin/env python3
"""serve.py — local server for Unix & Bash Lab (Python standard library only).

Usage: serve.py ROOT [HOST [PORT]]

Serves ROOT on HOST:PORT with caching disabled, and exposes a small loopback-only
JSON API used by the in-browser exercise editor:

  GET  /api/health              -> {"ok": true, "api": 1}
  GET  /api/answer?id=M/exNN    -> {"ok": true, "id": ..., "source": ..., "inWorkspace": bool}
  POST /api/check               -> {"ok": true, "id": ..., "passed": bool, "output": ...}

POST /api/check saves the submitted script to workspace/<module>/<exNN>/answer.sh
and runs the exercise's real Bash checker (scripts/lib/run_check.sh --record) in a
fresh scratch directory. The API only answers requests from the loopback interface
whose Host header names localhost, and POST requests must carry
`X-Lab-Request: check` plus a JSON body under 200 KB.
"""

from __future__ import annotations

import functools
import json
import re
import subprocess
import sys
import tempfile
import threading
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

ID_RE = re.compile(r"^[a-z0-9-]+/ex\d{2}$")
MAX_BODY = 200 * 1024
MAX_OUTPUT = 80_000
CHECK_TIMEOUT = 15

LOOPBACK_CLIENTS = {"127.0.0.1", "::1", "::ffff:127.0.0.1"}
LOCAL_HOSTNAMES = {"127.0.0.1", "localhost", "::1", "[::1]"}

# One checker at a time: keeps writes to answer.sh and .lab-results.json sequential.
_CHECK_LOCK = threading.Lock()


class LabHandler(SimpleHTTPRequestHandler):
    """Static handler with caching disabled plus the local checker API."""

    lab_root: Path = Path(".").resolve()

    def __init__(self, *args, directory=None, lab_root=None, **kwargs):
        if lab_root is not None:
            self.lab_root = Path(lab_root).resolve()
        super().__init__(*args, directory=directory, **kwargs)

    # ------------------------------------------------------------ plumbing

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, format: str, *args: object) -> None:  # noqa: A002
        # Keep the terminal clean: start.sh already printed the URL and stop hint.
        # Fatal startup errors (port in use, etc.) are still reported by Python.
        return

    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        try:
            self.wfile.write(body)
        except BrokenPipeError:
            pass

    # ----------------------------------------------------------- validation

    def _api_error(self, require_header: bool = False) -> str | None:
        client = self.client_address[0] if self.client_address else ""
        if client not in LOOPBACK_CLIENTS:
            return "the checker API only accepts requests from this machine"
        raw_host = (self.headers.get("Host") or "").strip().lower()
        if raw_host.startswith("["):
            hostname = raw_host.split("]", 1)[0] + "]"
        else:
            hostname = raw_host.split(":", 1)[0]
        if hostname not in LOCAL_HOSTNAMES:
            return "unexpected Host header"
        if require_header and self.headers.get("X-Lab-Request") != "check":
            return "missing X-Lab-Request: check header"
        return None

    def _exercise_dir(self, ex_id: object) -> Path | None:
        if not isinstance(ex_id, str) or not ID_RE.match(ex_id):
            return None
        exercises = (self.lab_root / "exercises").resolve()
        exdir = (exercises / ex_id).resolve()
        try:
            exdir.relative_to(exercises)
        except ValueError:
            return None
        if not (exdir / "exercise.json").is_file() or not (exdir / "check.sh").is_file():
            return None
        return exdir

    def _workspace_answer(self, ex_id: str) -> Path:
        module, ex = ex_id.split("/", 1)
        return self.lab_root / "workspace" / module / ex / "answer.sh"

    # ------------------------------------------------------------- requests

    def do_GET(self) -> None:  # noqa: N802 (stdlib naming)
        parsed = urlsplit(self.path)
        if parsed.path == "/api/health":
            problem = self._api_error()
            if problem:
                self._send_json(403, {"ok": False, "error": problem})
                return
            self._send_json(200, {"ok": True, "api": 1})
            return

        if parsed.path == "/api/answer":
            problem = self._api_error()
            if problem:
                self._send_json(403, {"ok": False, "error": problem})
                return
            ex_id = (parse_qs(parsed.query).get("id") or [""])[0]
            exdir = self._exercise_dir(ex_id)
            if exdir is None:
                self._send_json(404, {"ok": False, "error": "unknown exercise id"})
                return
            answer = self._workspace_answer(ex_id)
            try:
                if answer.is_file():
                    source = answer.read_text(encoding="utf-8", errors="replace")
                    in_workspace = True
                else:
                    source = (exdir / "answer.sh").read_text(encoding="utf-8", errors="replace")
                    in_workspace = False
            except OSError as exc:
                self._send_json(500, {"ok": False, "error": f"could not read the answer: {exc}"})
                return
            self._send_json(200, {"ok": True, "id": ex_id, "source": source, "inWorkspace": in_workspace})
            return

        if parsed.path.startswith("/api/"):
            self._send_json(404, {"ok": False, "error": "not found"})
            return

        super().do_GET()

    def do_POST(self) -> None:  # noqa: N802 (stdlib naming)
        parsed = urlsplit(self.path)
        if parsed.path != "/api/check":
            self._send_json(404, {"ok": False, "error": "not found"})
            return
        problem = self._api_error(require_header=True)
        if problem:
            self._send_json(403, {"ok": False, "error": problem})
            return

        content_type = (self.headers.get("Content-Type") or "").split(";", 1)[0].strip().lower()
        if content_type != "application/json":
            self._send_json(415, {"ok": False, "error": "Content-Type must be application/json"})
            return
        try:
            length = int(self.headers.get("Content-Length") or "")
        except ValueError:
            length = -1
        if length < 0:
            self._send_json(411, {"ok": False, "error": "a Content-Length header is required"})
            return
        if length > MAX_BODY:
            self._send_json(413, {"ok": False, "error": "answer is too large (limit 200 KB)"})
            return
        try:
            payload = json.loads(self.rfile.read(length).decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            self._send_json(400, {"ok": False, "error": "request body must be valid JSON"})
            return
        if not isinstance(payload, dict):
            self._send_json(400, {"ok": False, "error": "request body must be a JSON object"})
            return

        ex_id = payload.get("id")
        source = payload.get("source")
        exdir = self._exercise_dir(ex_id)
        if exdir is None:
            self._send_json(404, {"ok": False, "error": "unknown exercise id"})
            return
        if not isinstance(source, str):
            self._send_json(400, {"ok": False, "error": "source must be a string"})
            return

        assert isinstance(ex_id, str)  # narrowed by _exercise_dir
        answer = self._workspace_answer(ex_id)
        runner = self.lab_root / "scripts" / "lib" / "run_check.sh"
        if not runner.is_file():
            self._send_json(500, {"ok": False, "error": "scripts/lib/run_check.sh is missing"})
            return

        with _CHECK_LOCK:
            try:
                answer.parent.mkdir(parents=True, exist_ok=True)
                answer.write_text(source, encoding="utf-8")
                answer.chmod(0o755)
            except OSError as exc:
                self._send_json(500, {"ok": False, "error": f"could not save answer.sh: {exc}"})
                return
            passed, output = self._run_checker(runner, ex_id, answer)

        self._send_json(200, {"ok": True, "id": ex_id, "passed": passed, "output": output})

    def _run_checker(self, runner: Path, ex_id: str, answer: Path) -> tuple[bool, str]:
        cmd = [
            "bash",
            str(runner),
            ex_id,
            str(answer),
            "--record",
            "--timeout",
            str(CHECK_TIMEOUT),
        ]
        # Spool output to a temporary file so a noisy script cannot exhaust server memory.
        with tempfile.TemporaryFile() as out:
            try:
                proc = subprocess.run(
                    cmd,
                    cwd=str(self.lab_root),
                    stdin=subprocess.DEVNULL,
                    stdout=out,
                    stderr=subprocess.STDOUT,
                    timeout=CHECK_TIMEOUT + 15,
                    check=False,
                )
            except subprocess.TimeoutExpired:
                return False, "checker timed out before it finished (does your script wait for input?)"
            except OSError as exc:
                return False, f"could not run the checker: {exc}"
            out.seek(0)
            data = out.read(MAX_OUTPUT + 1)
        text = data[:MAX_OUTPUT].decode("utf-8", errors="replace")
        if len(data) > MAX_OUTPUT:
            text += "\n... output truncated ...\n"
        return proc.returncode == 0, text


def main(argv: list[str]) -> int:
    root = argv[1] if len(argv) > 1 else "."
    host = argv[2] if len(argv) > 2 else "127.0.0.1"
    try:
        port = int(argv[3]) if len(argv) > 3 else 8000
    except ValueError:
        print(f"serve: PORT must be a number (got {argv[3]!r})", file=sys.stderr)
        return 2
    handler = functools.partial(LabHandler, directory=root, lab_root=root)
    try:
        server = ThreadingHTTPServer((host, port), handler)
    except OSError as exc:
        print(f"serve: cannot listen on {host}:{port}: {exc}", file=sys.stderr)
        return 1
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
