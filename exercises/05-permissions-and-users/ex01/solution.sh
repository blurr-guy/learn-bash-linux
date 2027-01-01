#!/usr/bin/env bash
# Exercise 01 — Set three modes and prove them (reference solution)
set -euo pipefail

umask 022

printf 'classified\n' > secret.txt
chmod 600 secret.txt

printf 'shared with the team\n' > team.txt
chmod 640 team.txt

printf '#!/usr/bin/env bash\necho ok\n' > run.sh
chmod 755 run.sh

stat -c '%a %n' secret.txt team.txt run.sh
