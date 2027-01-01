#!/usr/bin/env bash
set -euo pipefail
exec 2>errors.log
printf '%s\n' start
printf '%s\n' 'warning: disk low' >&2
printf '%s\n' 'done'
