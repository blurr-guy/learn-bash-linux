#!/usr/bin/env bash
# Exercise 04 — Mock systemd unit parser
#
# Your script receives a systemd unit file path as $1.
# Print exactly three lines, in this order:
#   description=<Description from [Unit]>
#   exec_start=<ExecStart from [Service]>
#   wanted_by=<WantedBy from [Install]>
# Ignore blanks, comments (# or ;), lines without "=" and directives
# that appear in the wrong section. Exit 0 only if all three values exist.
#
# Try it yourself, then grade it from the lab folder:
#   ./check 17-scheduling-and-boot/ex04
