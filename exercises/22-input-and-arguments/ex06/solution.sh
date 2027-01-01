#!/usr/bin/env bash
set -euo pipefail
usage() { echo "usage: parse-opts.sh [-v]... [-q] [-o FILE] [-I DIR] [--] [ARG...]"; }
verbose=0
quiet=0
output=out.txt
includes=()
while [ "$#" -gt 0 ]; do
  tok=$1
  case $tok in
    --) shift; break ;;
    --verbose) verbose=$((verbose + 1)); shift ;;
    --quiet) quiet=1; shift ;;
    --help) usage; exit 0 ;;
    --output=*) output=${tok#*=}; shift ;;
    --output)
      if [ "$#" -lt 2 ]; then echo "parse-opts.sh: option --output needs a value" >&2; exit 2; fi
      output=$2; shift 2 ;;
    --include=*) includes+=("${tok#*=}"); shift ;;
    --include)
      if [ "$#" -lt 2 ]; then echo "parse-opts.sh: option --include needs a value" >&2; exit 2; fi
      includes+=("$2"); shift 2 ;;
    --*) printf 'parse-opts.sh: unknown option: %s\n' "$tok" >&2; exit 2 ;;
    -?*)
      rest=${tok#-}
      while [ -n "$rest" ]; do
        c=${rest:0:1}
        rest=${rest:1}
        case $c in
          v) verbose=$((verbose + 1)) ;;
          q) quiet=1 ;;
          h) usage; exit 0 ;;
          o|I)
            if [ -n "$rest" ]; then
              val=$rest
              rest=
            else
              if [ "$#" -lt 2 ]; then printf 'parse-opts.sh: option -%s needs a value\n' "$c" >&2; exit 2; fi
              val=$2
              shift
            fi
            if [ "$c" = o ]; then output=$val; else includes+=("$val"); fi ;;
          *) printf 'parse-opts.sh: unknown option: -%s\n' "$c" >&2; exit 2 ;;
        esac
      done
      shift ;;
    *) break ;;
  esac
done
printf 'verbose=%d\n' "$verbose"
printf 'quiet=%d\n' "$quiet"
printf 'output=%s\n' "$output"
for d in "${includes[@]}"; do
  printf 'include=%s\n' "$d"
done
for a in "$@"; do
  printf 'arg=%s\n' "$a"
done
