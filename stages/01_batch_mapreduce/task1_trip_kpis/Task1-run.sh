#!/bin/bash
# Usage: ./Task1-run.sh
# Must be run in the directory containing:
# - hadoop-streaming-3.1.4.jar
# - mapper.py
# - reducer.py

set -euo pipefail

JAR="./hadoop-streaming-3.1.4.jar"
INPUT="/Input/Trips.txt"
OUTPUT="/Output/Task1"
MAPPER="mapper.py"
REDUCER="reducer.py"

# Safety checks
if [ ! -f "$JAR" ]; then
  echo "ERROR: $JAR not found in current directory."
  exit 1
fi
if [ ! -f "$MAPPER" ] || [ ! -f "$REDUCER" ]; then
  echo "ERROR: mapper.py and reducer.py must be in current directory."
  exit 1
fi

# Make sure scripts are executable
chmod +x "$MAPPER" "$REDUCER"

# Remove previous output if exists
hdfs dfs -rm -r -f "$OUTPUT" || true

# Run Hadoop Streaming with 3 reducers
hadoop jar "$JAR" \
  -D mapreduce.job.reduces=3 \
  -files "$MAPPER","$REDUCER" \
  -mapper "python3 $MAPPER" \
  -reducer "python3 $REDUCER" \
  -input "$INPUT" \
  -output "$OUTPUT"

# Print location of results
echo "Job finished. Output directory: $OUTPUT"
echo "To view results:"
echo "hdfs dfs -ls $OUTPUT"
echo "hdfs dfs -cat $OUTPUT/part-* | head -n 50"

