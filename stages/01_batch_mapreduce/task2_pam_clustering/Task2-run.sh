#!/bin/bash
# Task 2 – PAM (k-medoids) with Hadoop Streaming
# Input:  /Input/Trips.txt
# Output: /Output/Task2
# Requires: initialization.txt, mapper.py, reducer.py, hadoop-streaming-3.1.4.jar

set -euo pipefail

JAR=./hadoop-streaming-3.1.4.jar
INIT=./initialization.txt

if [[ ! -f "$JAR" || ! -f "$INIT" ]]; then
  echo "Missing $JAR or $INIT in this folder." >&2
  exit 1
fi

# Parse initialization.txt -> medoids.txt + medoids_ids.txt
python3 prep_init.py "$INIT"

# Get v (iteration limit) from prep_init_out.txt
V=$(cat prep_init_out.txt)

# Ensure input exists
hadoop fs -test -f /Input/Trips.txt || { echo "HDFS /Input/Trips.txt not found"; exit 1; }

# Clean previous final output
hadoop fs -rm -r -f /Output/Task2 >/dev/null 2>&1 || true

ITER=1
FINAL_SRC=""
while [[ $ITER -le $V ]]; do
  OUTDIR=/Output/Task2_iter${ITER}
  hadoop fs -rm -r -f "$OUTDIR" >/dev/null 2>&1 || true

  hadoop jar "$JAR" \
    -D mapred.reduce.tasks=3 \
    -D stream.num.map.output.key.fields=1 \
    -D mapred.text.key.partitioner.options=-k1,1 \
    -partitioner org.apache.hadoop.mapred.lib.KeyFieldBasedPartitioner \
    -file ./medoids.txt \
    -file ./mapper.py  -mapper ./mapper.py \
    -file ./reducer.py -reducer ./reducer.py \
    -input /Input/Trips.txt \
    -output "$OUTDIR"

  hadoop fs -getmerge "$OUTDIR/part*" medoids_iter_ids.txt

  echo "Iteration ${ITER}"
  python3 print_iter_medoids.py medoids_iter_ids.txt

  if python3 compare_ids.py medoids_ids.txt medoids_iter_ids.txt ; then
    FINAL_SRC="$OUTDIR"
    break
  fi

  python3 strip_ids.py medoids_iter_ids.txt > medoids.txt
  cp medoids_iter_ids.txt medoids_ids.txt
  FINAL_SRC="$OUTDIR"
  ITER=$((ITER+1))
done

# Final output
hadoop fs -rm -r -f /Output/Task2 >/dev/null 2>&1 || true
hadoop fs -mkdir -p /Output/Task2
python3 strip_ids.py medoids_iter_ids.txt > Task2_output.txt
hadoop fs -put -f Task2_output.txt /Output/Task2/part-00000

echo "Final medoids ready in /Output/Task2."
echo "Check with:"
echo "  hadoop fs -getmerge /Output/Task2/part* Task2_output.txt && cat Task2_output.txt"
