#!/usr/bin/env python3
import sys

for line in sys.stdin:
    line = line.strip()
    if not line or '\t' not in line:
        continue
    print(line)  # Pass through (company_id \t 1)
