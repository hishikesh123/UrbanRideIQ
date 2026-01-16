#!/usr/bin/env python3
import sys

current_taxi = None
company_id = None
trip_counts = 0

for line in sys.stdin:
    line = line.strip()
    if not line or '\t' not in line:
        continue

    taxi_id, record = line.split("\t", 1)

    if current_taxi != taxi_id:
        # Flush previous taxi trips
        if company_id is not None:
            for _ in range(trip_counts):
                print(f"{company_id}\t1")
        # Reset for new taxi
        current_taxi = taxi_id
        company_id = None
        trip_counts = 0

    tag, value = record.split(",", 1)
    if tag == "COMPANY":
        company_id = value
    elif tag == "TRIP":
        trip_counts += 1

# Flush last taxi
if company_id is not None:
    for _ in range(trip_counts):
        print(f"{company_id}\t1")
