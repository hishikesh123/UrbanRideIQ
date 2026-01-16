#!/usr/bin/env python3
import sys

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue

    # Skip headers
    if "Taxi#" in line or "Trip#" in line:
        continue

    parts = line.split(",")

    # Taxi record: Taxi#, company, model, year
    if len(parts) == 4:
        taxi_id, company_id, model, year = parts
        print(f"{taxi_id}\tCOMPANY,{company_id}")

    # Trip record: Trip#, Taxi#, ...
    elif len(parts) >= 2:
        trip_id, taxi_id = parts[0], parts[1]
        print(f"{taxi_id}\tTRIP,1")
