#!/usr/bin/env bash
# Exercise 02 — Generate a crontab from plain-English specs
#
# Your script receives a spec file path as $1.
# Translate each spec line into one five-field crontab line:
#   daily HH:MM CMD            ->  M H * * * CMD
#   weekly DAY HH:MM CMD       ->  M H * * D CMD   (sun=0, mon=1, ... sat=6)
#   monthly HH:MM CMD          ->  M H 1 * * CMD
#   every N minutes CMD        ->  */N * * * * CMD
# Drop leading zeros from hour and minute; keep CMD unchanged.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex02
