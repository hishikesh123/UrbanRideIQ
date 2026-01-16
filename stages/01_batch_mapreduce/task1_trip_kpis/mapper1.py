#!/usr/bin/env python3
import sys
import csv

combiner = {}

def classify(distance):
    d = float(distance)
    if d >= 200:
        return "long"
    elif d >= 100:
        return "medium"
    else:
        return "short"

def flush():
    for key, (count, total, max_fare, min_fare) in combiner.items():
        print(f"{key}\t{count}|{total:.6f}|{max_fare:.6f}|{min_fare:.6f}")

reader = csv.reader(sys.stdin)
for row in reader:
    if not row or row[0].lower().startswith("trip"):
        continue
    try:
        taxi = row[1]
        fare = float(row[2])
        dist = float(row[3])
    except:
        continue

    ttype = classify(dist)
    key = f"{taxi}|{ttype}"

    if key not in combiner:
        combiner[key] = [0, 0.0, float("-inf"), float("inf")]
    stats = combiner[key]
    stats[0] += 1
    stats[1] += fare
    stats[2] = max(stats[2], fare)
    stats[3] = min(stats[3], fare)

flush()
