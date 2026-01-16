#!/usr/bin/env python3
import sys

for line in sys.stdin:
    line = line.strip()
    if not line or '\t' not in line:
        continue

    company_id, total_trips = line.split("\t")
    print(f"{total_trips}\t{company_id}")  # Swap to sort by trip count
