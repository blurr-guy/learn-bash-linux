#!/usr/bin/env bash
# Exercise 04 — Name that machine (reference solution)
set -euo pipefail

echo "kernel: $(uname -s)"
echo "machine: $(uname -m)"
echo "host: $(hostname)"
