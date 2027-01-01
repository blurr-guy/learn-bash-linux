#!/usr/bin/env bash
# Exercise 06 — Payroll report with a quarantine file  (11-awk-text-processing/ex06)
#
# employees.csv: id,name,department,salary,start_date (header + messy rows).
# 1. Skip the header and blank lines.
# 2. Rows with NF != 5 or a non-numeric $4 are written verbatim to rejects.txt.
# 3. Valid rows produce an alphabetical department report, then TOTAL and TOP:
#      Engineering 5 355500
#      Finance 3 175000
#      HR 1 47000
#      Marketing 1 52000
#      Support 2 85500
#      TOTAL 12 715000
#      TOP Vikram Joshi 81000
#    rejects.txt must contain, in order:
#      2,"Doe, Jane",Marketing,58000,2020-11-03
#      7,"Singh, Ankit",Engineering,75000,2017-05-30
#      13,"D'Souza, Maria",HR,49000,2020-10-22
#
# Grade your work from the lab folder:
#   ./check 11-awk-text-processing/ex06
