#!/bin/bash
# ------------------------------------------------------------
# Stage 3: Spark Streaming (HDFS Monitoring)
# Course: COSC2637 / COSC2633 Big Data Processing
# ------------------------------------------------------------

# Fail fast on errors
set -e

# ===== CONFIGURATION =====
JAR_NAME="a3.jar"
MAIN_CLASS="streaming.a3"

# HDFS paths (as per assignment spec)
INPUT_DIR="hdfs:///input"
OUTPUT_DIR="hdfs:///output"

# ===== BASIC VALIDATION =====
if [ ! -f "$JAR_NAME" ]; then
  echo "ERROR: $JAR_NAME not found in current directory."
  exit 1
fi

echo "Starting Spark Streaming job..."
echo "Jar       : $JAR_NAME"
echo "Main class: $MAIN_CLASS"
echo "Input HDFS: $INPUT_DIR"
echo "Output HDFS: $OUTPUT_DIR"
echo "--------------------------------------------"

# ===== OPTIONAL CLEANUP (SAFE FOR PORTFOLIO USE) =====
# Comment these out if you want to preserve previous outputs
hdfs dfs -rm -r -f ${OUTPUT_DIR}/task1-* || true
hdfs dfs -rm -r -f ${OUTPUT_DIR}/task2-* || true
hdfs dfs -rm -r -f ${OUTPUT_DIR}/task3-* || true

# ===== SUBMIT SPARK STREAMING JOB =====
spark-submit \
  --class ${MAIN_CLASS} \
  --master yarn \
  --deploy-mode client \
  ${JAR_NAME} \
  ${INPUT_DIR} \
  ${OUTPUT_DIR}

echo "--------------------------------------------"
echo "Spark Streaming job submitted successfully."
echo "Monitor outputs under:"
echo "  ${OUTPUT_DIR}/task1-xxx"
echo "  ${OUTPUT_DIR}/task2-xxx"
echo "  ${OUTPUT_DIR}/task3-xxx"
