#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "usage: stage-status.sh CODE1 CODE2 CODE3" >&2; exit 2; fi
for raw in "$@"; do
  if ! [[ $raw =~ ^[0-9]+$ ]]; then echo "usage: stage-status.sh CODE1 CODE2 CODE3" >&2; exit 2; fi
  if [ $((10#$raw)) -gt 125 ]; then echo "usage: stage-status.sh CODE1 CODE2 CODE3" >&2; exit 2; fi
done
c1=$((10#$1)); c2=$((10#$2)); c3=$((10#$3))
set +e
set -o pipefail
bash -c "exit $c1" | bash -c "exit $c2" | bash -c "exit $c3"
s=("${PIPESTATUS[@]}")
set +o pipefail
pf=0
for st in "${s[@]}"; do
  if [ "$st" -ne 0 ]; then pf=$st; fi
done
printf 'pipefail=%d\n' "$pf"
printf 'stages=%s %s %s\n' "${s[0]}" "${s[1]}" "${s[2]}"
