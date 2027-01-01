#!/usr/bin/env bash
# Exercise 04 — Hard and soft, after the original is gone (reference solution)
set -euo pipefail

printf 'payload\n' > orig.txt
ln orig.txt same.txt
ln -s orig.txt shortcut.txt
rm orig.txt

printf 'same=%s\n' "$(cat same.txt)"
if [ -L shortcut.txt ]; then echo "shortcut_alive=yes"; else echo "shortcut_alive=no"; fi
if [ -e shortcut.txt ]; then echo "shortcut_valid=yes"; else echo "shortcut_valid=no"; fi
if [ -e shortcut.txt ] && [ same.txt -ef shortcut.txt ]; then echo "same_same_inode=yes"; else echo "same_same_inode=no"; fi

printf 'revived\n' > orig.txt
printf 'shortcut_now=%s\n' "$(cat shortcut.txt)"
