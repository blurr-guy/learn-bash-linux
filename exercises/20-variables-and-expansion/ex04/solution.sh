#!/usr/bin/env bash
set -euo pipefail
#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then
  echo "usage: calc.sh OP A B" >&2
  exit 2
fi
op=$1
parse_int() {
  local raw=$1
  if ! [[ $raw =~ ^-?[0-9]+$ ]]; then
    printf 'calc.sh: bad number: %s\n' "$raw" >&2
    exit 2
  fi
  if [[ $raw == -* ]]; then
    printf '%s' "-$((10#${raw#-}))"
  else
    printf '%s' "$((10#$raw))"
  fi
}
a=$(parse_int "$2")
b=$(parse_int "$3")
case $op in
  add) printf '%s\n' "$((a + b))" ;;
  sub) printf '%s\n' "$((a - b))" ;;
  mul) printf '%s\n' "$((a * b))" ;;
  div)
    if [ "$b" -eq 0 ]; then echo "error: division by zero" >&2; exit 3; fi
    printf '%s\n' "$((a / b))" ;;
  mod)
    if [ "$b" -eq 0 ]; then echo "error: division by zero" >&2; exit 3; fi
    printf '%s\n' "$((a % b))" ;;
  pow)
    if [ "$b" -lt 0 ]; then printf 'calc.sh: bad exponent: %s\n' "$3" >&2; exit 2; fi
    printf '%s\n' "$((a ** b))" ;;
  *) printf 'calc.sh: unknown op: %s\n' "$op" >&2; exit 2 ;;
esac
