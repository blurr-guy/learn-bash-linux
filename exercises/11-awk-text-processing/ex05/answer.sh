#!/usr/bin/env bash
# Exercise 05 — Data-quality audit of employees.csv  (11-awk-text-processing/ex05)
#
# employees.csv: id,name,department,salary,start_date
# Audit every line after the header. A line is valid only when NF == 5 and
# field 4 is all digits; blank lines and quoted-comma rows are malformed.
# Print exactly:
#   rows 16
#   valid 12
#   malformed 4
#   payroll 715000
#   average 59583.33
#
# Grade your work from the lab folder:
#   ./check 11-awk-text-processing/ex05
