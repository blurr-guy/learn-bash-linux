#!/usr/bin/env bash
set -euo pipefail
tee raw.txt | awk 'NF'
