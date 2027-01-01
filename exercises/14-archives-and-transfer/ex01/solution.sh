#!/usr/bin/env bash
# Exercise 01 — Archive the backup folder (reference solution)
set -euo pipefail

tar -czf backup.tar.gz backup-src
tar -tzf backup.tar.gz | grep -v '/$' | sort
