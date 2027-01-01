#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: dispatch.sh FILENAME" >&2; exit 2; fi
base=${1##*/}
base=${base,,}
ext=
if [[ $base == ?*.* ]]; then ext=${base##*.}; fi
case $ext in
  sh|bash) kind=shell ;;
  py) kind=python ;;
  c|h) kind=c ;;
  md|txt) kind=docs ;;
  jpg|jpeg|png) kind=image ;;
  *) kind=unknown ;;
esac
printf '%s %s\n' "$base" "$kind"
