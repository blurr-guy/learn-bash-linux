#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: token.sh TOKEN" >&2; exit 2; fi
t=$1
if [ -z "$t" ]; then kind=empty
elif [[ $t =~ ^[+*/%-]$ ]]; then kind=operator
elif [[ $t == 0[xX]* ]]; then
  if [[ $t =~ ^0[xX][0-9A-Fa-f]+$ ]]; then kind=hex; else kind=other; fi
elif [[ $t =~ ^-?[0-9]+$ ]]; then kind=int
elif [[ $t =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then kind=ident
else kind=other
fi
printf 'kind=%s\n' "$kind"
