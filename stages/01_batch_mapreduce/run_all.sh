#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Stage 1 (MapReduce): Task1 -> Task2 -> Task3"

echo "==> Task 1"
( cd "$ROOT/task1_trip_kpis" && chmod +x Task1-run.sh && ./Task1-run.sh )

echo "==> Task 2"
( cd "$ROOT/task2_pam_clustering" && chmod +x Task2-run.sh && ./Task2-run.sh )

echo "==> Task 3"
( cd "$ROOT/task3_taxi_trip_join_topk" && chmod +x Task3-run.sh && ./Task3-run.sh )

echo "Stage 1 complete."

