#!/usr/bin/env bash
# Exercise 02 — A listing you can trust (reference solution)
set -euo pipefail
export LC_ALL=C

cd fakefs
echo '== top =='
ls -1
echo '== dirs =='
# shellcheck disable=SC2035  # ls -d */ is the flag combination being taught
ls -d */
echo '== docs =='
ls -1R docs
