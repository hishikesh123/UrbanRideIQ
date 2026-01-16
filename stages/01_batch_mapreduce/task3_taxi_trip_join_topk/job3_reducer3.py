#!/usr/bin/env python3
import sys

for line in sys.stdin:
    line = line.strip()
    if not line or '\t' not in line:
        continue

    total_trips, company_id = line.split("\t")
    print(f"{company_id}\t{total_trips}")  # Restore order company_id \t total_trips
