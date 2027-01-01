#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: sign.sh N" >&2; exit 2; fi
raw=$1
if ! [[ $raw =~ ^-?[0-9]+$ ]]; then echo "usage: sign.sh N" >&2; exit 2; fi
neg=0
digits=$raw
if [[ $raw == -* ]]; then neg=1; digits=${raw#-}; fi
n=$((10#$digits))
if [ "$n" -eq 0 ]; then echo zero
elif [ "$neg" -eq 1 ]; then echo negative
else echo positive
fi
