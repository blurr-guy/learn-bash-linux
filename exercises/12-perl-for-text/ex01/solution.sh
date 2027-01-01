#!/usr/bin/env bash
set -euo pipefail
exec perl -pe 'tr/a-z/A-Z/'
