#!/usr/bin/env bash
set -euo pipefail
cat > app.conf <<'EOF'
name=lab
literal=$HOME and `date`
EOF
cat app.conf
printf 'version=1\n' >> app.conf
