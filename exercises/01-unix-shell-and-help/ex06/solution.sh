#!/usr/bin/env bash
# Exercise 06 — Builtin, file, or keyword? (reference solution)
set -euo pipefail

echo "ls: $(type -t ls)"
echo "cd: $(type -t cd)"
echo "echo: $(type -t echo)"
echo "man: $(type -t man)"
echo "if: $(type -t if)"
echo "printf: $(type -t printf)"
