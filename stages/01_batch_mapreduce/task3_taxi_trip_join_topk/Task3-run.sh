#!/bin/bash

JAR=hadoop-streaming-3.1.4.jar

# Clean old outputs
hadoop fs -rm -r -f /Output/Task3
hadoop fs -rm -r -f /Output/tmp1
hadoop fs -rm -r -f /Output/tmp2

# Job 1: Join Trips + Taxis
hadoop jar $JAR \
  -D mapreduce.job.reduces=3 \
  -input /Trips.txt -input /Taxis.txt \
  -output /Output/tmp1 \
  -mapper job1_mapper.py \
  -reducer job1_reducer.py \
  -file job1_mapper.py \
  -file job1_reducer.py

# Job 2: Count trips per company
hadoop jar $JAR \
  -D mapreduce.job.reduces=3 \
  -input /Output/tmp1 \
  -output /Output/tmp2 \
  -mapper job2_mapper.py \
  -reducer job2_reducer.py \
  -file job2_mapper.py \
  -file job2_reducer.py

# Job 3: Sort by count ascending
hadoop jar $JAR \
  -D mapreduce.job.reduces=3 \
  -input /Output/tmp2 \
  -output /Output/Task3 \
  -mapper job3_mapper.py \
  -reducer job3_reducer.py \
  -file job3_mapper.py \
  -file job3_reducer.py

# Clean temp dirs
hadoop fs -rm -r -f /Output/tmp1
hadoop fs -rm -r -f /Output/tmp2
