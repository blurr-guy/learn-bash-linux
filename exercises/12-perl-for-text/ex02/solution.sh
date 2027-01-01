#!/usr/bin/env bash
set -euo pipefail
exec perl -lane '$c{$_}++ for @F; END { print "$_ $c{$_}" for sort { $c{$b} <=> $c{$a} || $a cmp $b } keys %c }'
