#!/usr/bin/env bash
# Exercise 06 — Build a safe-cron installer
#
# Usage: answer.sh CANDIDATES SAFE_OUT
# Read candidate crontab lines from $1 and write accepted lines to $2.
# Report rejected jobs on stdout as "<original line>: <problem>":
#   too-few-fields | bad-minute | bad-hour | command-not-absolute
# Copy NAME=value assignments unchanged. Normalize valid jobs to single
# spaces and escape unescaped % in the command as \%.
# Always create $2. Exit 1 if any job was rejected, otherwise 0.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex06
