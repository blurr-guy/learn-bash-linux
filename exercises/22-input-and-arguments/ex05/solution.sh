#!/usr/bin/env bash
set -euo pipefail
usage() { echo "usage: take-lines.sh [-s] [-n N] [--] [FILE]"; }
skip=0
raw_n=5
file=
have_file=0
while [ "$#" -gt 0 ]; do
  tok=$1
  case $tok in
    -h|--help) usage; exit 0 ;;
    -s|--skip-empty) skip=1; shift ;;
    -n|--lines)
      if [ "$#" -lt 2 ]; then printf 'take-lines.sh: option %s requires a value\n' "$tok" >&2; exit 2; fi
      raw_n=$2; shift 2 ;;
    --lines=*) raw_n=${tok#*=}; shift ;;
    --) shift; break ;;
    --*) printf 'take-lines.sh: unknown option: %s\n' "$tok" >&2; exit 2 ;;
    -?*)
      rest=${tok#-}
      while [ -n "$rest" ]; do
        c=${rest:0:1}; rest=${rest:1}
        case $c in
          s) skip=1 ;;
          h) usage; exit 0 ;;
          n)
            if [ -n "$rest" ]; then
              raw_n=$rest; rest=
            else
              if [ "$#" -lt 2 ]; then printf 'take-lines.sh: option -n requires a value\n' >&2; exit 2; fi
              raw_n=$2; shift
            fi ;;
          *) printf 'take-lines.sh: unknown option: -%s\n' "$c" >&2; exit 2 ;;
        esac
      done
      shift ;;
    *) break ;;
  esac
done
while [ "$#" -gt 0 ]; do
  if [ "$have_file" -eq 0 ]; then
    file=$1; have_file=1; shift
  else
    printf 'take-lines.sh: unexpected argument: %s\n' "$1" >&2
    exit 2
  fi
done
if ! [[ $raw_n =~ ^[0-9]+$ ]]; then printf 'take-lines.sh: bad N: %s\n' "$raw_n" >&2; exit 2; fi
limit=$((10#$raw_n))
if [ "$limit" -lt 1 ] || [ "$limit" -gt 1000 ]; then printf 'take-lines.sh: bad N: %s\n' "$raw_n" >&2; exit 2; fi
if [ "$have_file" -eq 1 ] && [ "$file" != "-" ]; then
  if [ ! -f "$file" ] || [ ! -r "$file" ]; then
    printf 'take-lines.sh: cannot read: %s\n' "$file" >&2
    exit 1
  fi
fi
printed=0
take_one() {
  if [ "$skip" -eq 1 ] && [ -z "$1" ]; then
    return 0
  fi
  printf '%s\n' "$1"
  printed=$((printed + 1))
}
if [ "$have_file" -eq 0 ] || [ "$file" = "-" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    take_one "$line"
    if [ "$printed" -ge "$limit" ]; then break; fi
  done
else
  while IFS= read -r line || [ -n "$line" ]; do
    take_one "$line"
    if [ "$printed" -ge "$limit" ]; then break; fi
  done < "$file"
fi
