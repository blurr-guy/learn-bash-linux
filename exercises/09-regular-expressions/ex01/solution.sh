#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: integer.sh VALUE" >&2; exit 2; fi
if [[ $1 =~ ^[0-9]+$ ]]; then echo integer; else echo not-integer; fi
