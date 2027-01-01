#!/usr/bin/env bash
set -euo pipefail
exec perl -F, -lane 'next if $. == 1; $t += $F[1]; $n++; END { printf "total=%d items=%d\n", $t + 0, $n + 0 }'
