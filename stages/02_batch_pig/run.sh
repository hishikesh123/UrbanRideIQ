#!/bin/bash
set -euo pipefail

# ----------------------------
# Stage 2 (Batch Pig) Runner
# Requires: a2.pig and fare_band.py in the SAME directory as this script
# ----------------------------

# Clean previous HDFS outputs (ignore if not present)
hadoop fs -rm -r -f /Output/clean_trips || true
hadoop fs -rm -r -f /Output/enriched_trips || true
hadoop fs -rm -r -f /Output/company_stats || true
hadoop fs -rm -r -f /Output/fare_bands_by_company || true

# Execute Pig script on MapReduce backend
pig -x mapreduce a2.pig

# Export results from HDFS to local files (handy for portfolio evidence)
hadoop fs -cat /Output/clean_trips/part* > t1_output.txt
hadoop fs -cat /Output/enriched_trips/part* > t2_output.txt
hadoop fs -cat /Output/company_stats/part* > t3_output.txt
hadoop fs -cat /Output/fare_bands_by_company/part* > t4_output.txt

echo "Done. Outputs saved locally: t1_output.txt t2_output.txt t3_output.txt t4_output.txt"

