#!/usr/bin/env bash
set -euo pipefail
LC_ALL=C grep -Eo '^[0-9]{4}-[0-9]{2}-[0-9]{2} ERROR code=[0-9]+' | awk '{ print $1, $3 }' || true
