#!/usr/bin/env python3
import sys

current_company = None
count = 0

for line in sys.stdin:
    line = line.strip()
    if not line or '\t' not in line:
        continue

    company_id, trip_count = line.split("\t")
    try:
        trip_count = int(trip_count)
    except ValueError:
        continue

    if current_company != company_id:
        if current_company is not None:
            print(f"{current_company}\t{count}")
        current_company = company_id
        count = trip_count
    else:
        count += trip_count

# Output last company
if current_company is not None:
    print(f"{current_company}\t{count}")
