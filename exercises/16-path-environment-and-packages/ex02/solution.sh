#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: export-demo.sh NAME VALUE" >&2; exit 2; fi
name=$1 value=$2
if ! [[ $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then printf 'export-demo.sh: bad name: %s\n' "$name" >&2; exit 2; fi
export "$name=$value"
printf 'exported=%s\n' "${!name}"
bash -c "printf 'child=%s\\n' \"\${$name:-unset}\""
# shellcheck disable=SC2034
LOCAL_TMP=$value
bash -c 'printf "local=%s\n" "${LOCAL_TMP:-unset}"'
unset "$name"
printf 'after=%s\n' "${!name:-unset}"
