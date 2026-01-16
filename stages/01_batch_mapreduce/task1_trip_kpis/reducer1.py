#!/usr/bin/env python3
import sys

current_key = None
count_sum = 0
fare_sum = 0.0
max_fare = float("-inf")
min_fare = float("inf")

def emit(key, count_sum, fare_sum, max_fare, min_fare):
    taxi, ttype = key.split("|")
    avg = fare_sum / count_sum if count_sum > 0 else 0
    print(f"{taxi}\t{ttype}\t{count_sum}\t{max_fare:.2f}\t{min_fare:.2f}\t{avg:.2f}")

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    key, values = line.split("\t")
    count, total, maxv, minv = values.split("|")
    count = int(count)
    total = float(total)
    maxv = float(maxv)
    minv = float(minv)

    if current_key is None:
        current_key = key
        count_sum = count
        fare_sum = total
        max_fare = maxv
        min_fare = minv
    elif key == current_key:
        count_sum += count
        fare_sum += total
        max_fare = max(max_fare, maxv)
        min_fare = min(min_fare, minv)
    else:
        emit(current_key, count_sum, fare_sum, max_fare, min_fare)
        current_key = key
        count_sum = count
        fare_sum = total
        max_fare = maxv
        min_fare = minv

if current_key:
    emit(current_key, count_sum, fare_sum, max_fare, min_fare)
