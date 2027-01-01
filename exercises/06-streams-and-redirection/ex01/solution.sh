#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' 'stdout line one' 'stdout line two'
printf '%s\n' 'stderr line one' >&2
