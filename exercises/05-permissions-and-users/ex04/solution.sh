#!/usr/bin/env bash
# Exercise 04 — Audit a tree with find -perm (reference solution)
set -euo pipefail

umask 022
rm -rf audit
mkdir -p audit/shared audit/plain

printf 'notes\n' > audit/notes.txt
chmod 644 audit/notes.txt

printf 'open to everyone\n' > audit/open.txt
chmod 666 audit/open.txt

printf 'private\n' > audit/secret.txt
chmod 600 audit/secret.txt

printf '#!/bin/sh\necho helper\n' > audit/helper
chmod 4755 audit/helper

printf '#!/bin/sh\necho runner\n' > audit/runner
chmod 2755 audit/runner

chmod 1777 audit/shared
chmod 755 audit/plain

printf 'world-writable:\n'
find audit -perm -o+w | sort

printf 'special:\n'
find audit -perm /7000 | sort
