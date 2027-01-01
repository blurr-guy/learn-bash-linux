#!/usr/bin/env bash
# Exercise 03 — Log triage report
#
# Print exactly five lines for fakefs/logs and app.log:
#   error-lines=...     lines containing [ERROR] in fakefs/logs/**/*.log
#   error-files=...     the .log file(s) under fakefs/logs containing [ERROR]
#   non-info=...        lines in app.log that do NOT contain INFO
#   timeout-lines=...   lines in app.log that contain timeout
#   first-warn=...      first [WARN] line from fakefs/logs, without a file prefix
#
# Try it yourself, then grade it from the lab folder:
#   ./check 08-finding-and-searching/ex03
