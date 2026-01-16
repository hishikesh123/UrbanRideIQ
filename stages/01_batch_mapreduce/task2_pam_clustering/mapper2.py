# PAM assignment step (Hadoop Streaming mapper)
# Reads current medoids from "medoids.txt"
# Emits:
#   cluster_id -> MEDOID|x,y  (dummy record so reducer sees the cluster even if empty)
#   cluster_id -> POINT|x,y   (for each trip drop-off)

import sys, math, csv

def load_medoids(path="medoids.txt"):
    meds = []
    with open(path, "r") as f:
        for line in f:
            line=line.strip()
            if not line:
                continue
            parts = line.replace(",", " ").split()
            if len(parts) < 2:
                continue
            x, y = float(parts[0]), float(parts[1])
            meds.append((x, y))
    return meds

def euclid2(a, b):
    dx = a[0]-b[0]
    dy = a[1]-b[1]
    return dx*dx + dy*dy

def main():
    medoids = load_medoids()

    # Emit dummy medoid line per cluster
    for cid, (mx, my) in enumerate(medoids):
        print(f"{cid}\tMEDOID|{mx:.6f},{my:.6f}")

    reader = csv.reader(sys.stdin)
    for row in reader:
        # Trips.txt has 8 columns: Trip#, Taxi#, fare, distance, pickup_x, pickup_y, dropoff_x, dropoff_y
        if len(row) < 8:
            continue
        try:
            dx = float(row[6])
            dy = float(row[7])
        except ValueError:
            continue

        # Assign to nearest medoid
        best_cid = 0
        best_d2  = float("inf")
        p = (dx, dy)
        for cid, m in enumerate(medoids):
            d2 = euclid2(p, m)
            if d2 < best_d2:
                best_d2 = d2
                best_cid = cid

        print(f"{best_cid}\tPOINT|{dx:.6f},{dy:.6f}")

if __name__ == "__main__":
    main()
