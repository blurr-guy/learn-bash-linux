#!/usr/bin/env bash
# Exercise 02 — Size, depth and permissions
#
# Print three sorted sections for the fakefs/ tree:
#   BIG LOGS:    regular *.log files strictly larger than 60 bytes, any depth
#   TOP LEVEL:   regular files directly inside fakefs (depth 1)
#   EXECUTABLE:  regular files with the owner execute bit set
#
# Try it yourself, then grade it from the lab folder:
#   ./check 08-finding-and-searching/ex02
