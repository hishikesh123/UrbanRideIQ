# PAM update step (Hadoop Streaming reducer)
# Input  (key \t value):
#   key   = cluster_id (int)
#   value = "MEDOID|x,y"  (dummy record with previous medoid for fallback)
#        or "POINT|x,y"   (assigned drop-off point)
# Output (per cluster_id):
#   "<cluster_id>\t<x>\t<y>"   where (x,y) is the new medoid (point minimizing sum of distances)

import sys, math

def euclid(a, b):
    dx = a[0] - b[0]
    dy = a[1] - b[1]
    return math.hypot(dx, dy)

def emit(cid, x, y):
    # keep 6-decimal formatting for stability
    print(f"{cid}\t{format(x, '.6f')}\t{format(y, '.6f')}")

def flush_cluster(cid, points, fallback_medoid):
    # If no points reached this reducer for the cluster, keep the previous medoid
    if not points:
        emit(cid, fallback_medoid[0], fallback_medoid[1])
        return

    # PAM: choose the point with MIN total distance to all other points in the cluster
    best_sum = float("inf")
    best_p = points[0]
    n = len(points)
    for i in range(n):
        pi = points[i]
        s = 0.0
        # include distance to itself (0) is harmless and simpler
        for j in range(n):
            s += euclid(pi, points[j])
        if s < best_sum:
            best_sum = s
            best_p = pi

    emit(cid, best_p[0], best_p[1])

def main():
    current_cid = None
    points = []
    fallback_medoid = (0.0, 0.0)  # will be set by MEDOID record

    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue

        try:
            k_str, payload = line.split("\t", 1)
            cid = int(k_str)
        except ValueError:
            continue

        # new cluster boundary -> finalize previous
        if current_cid is None:
            current_cid = cid
        elif cid != current_cid:
            flush_cluster(current_cid, points, fallback_medoid)
            current_cid = cid
            points = []
            fallback_medoid = (0.0, 0.0)

        try:
            tag, coords = payload.split("|", 1)
            x_str, y_str = coords.split(",", 1)
            x, y = float(x_str), float(y_str)
        except Exception:
            continue

        if tag == "MEDOID":
            fallback_medoid = (x, y)
        elif tag == "POINT":
            points.append((x, y))

    # flush last cluster
    if current_cid is not None:
        flush_cluster(current_cid, points, fallback_medoid)

if __name__ == "__main__":
    main()
