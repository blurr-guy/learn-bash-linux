#!/usr/bin/env bash
set -euo pipefail
exec perl -ne 'if (/^\S+\s+(\w+)/) { $c{$1}++ } END { print "$_ $c{$_}\n" for sort keys %c }'
