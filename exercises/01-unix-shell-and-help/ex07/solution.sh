#!/usr/bin/env bash
# Exercise 07 — One-line introduction (reference solution)
set -euo pipefail

echo "$(whoami)@$(hostname) ($(uname -s))"
