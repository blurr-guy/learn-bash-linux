#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: greet-card.sh NAME" >&2; exit 2; fi
name=$1
cat <<EOF
Hello, $name!
EOF
cat <<'EOF'
literal: $NAME
EOF
read -r val <<< "$name"
val=${val^^}
printf 'upper=%s\n' "$val"
