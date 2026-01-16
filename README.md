# UrbanRideIQ – End-to-End Big Data Analytics Platform

UrbanRideIQ is an end-to-end big data analytics platform built on **AWS EMR + HDFS** that combines:
- **Batch analytics** with **Hadoop MapReduce** (Python streaming) and **Apache Pig**, and
- **Near-real-time monitoring** with **Spark Streaming (Scala)**

It processes trip-style datasets to generate **operational KPIs** (counts, aggregates, joins/enrichment) and **streaming insights** (word frequency + co-occurrence analytics) in a reproducible, EMR-native workflow.

---

## Why this project matters

Urban mobility platforms and ride-hailing ecosystems need:
- reliable batch KPIs (e.g., company-level trip volume, distance/fare summaries),
- scalable joins/enrichment (trip + taxi + company dimensions),
- and streaming observability to detect patterns and trends as new data lands.

UrbanRideIQ demonstrates a production-style architecture using the “right tool for the job”:
- MapReduce for scalable batch computation,
- Pig for expressive ETL/enrichment workflows,
- Spark Streaming for continuous processing with stateful updates.

---

## Key features

### Batch lane (Hadoop MapReduce + Pig)
- **MapReduce (Python Streaming)**
  - Scalable per-entity aggregations (counts, min/max/avg) designed for large files (line-by-line processing)
  - Reducer-friendly output formatting and deterministic results
- **Apache Pig ETL**
  - Load/clean data with schemas
  - Inner joins across fact + dimensions (enrichment)
  - Aggregations for company-level KPIs
  - Optional: Pig UDF for fare banding / bucketing

### Streaming lane (Spark Streaming – Scala)
- Monitors an HDFS input directory at a fixed batch interval
- Produces:
  - Task 1: per-batch word frequency
  - Task 2: per-batch co-occurrence frequency
  - Task 3: stateful co-occurrence accumulation with `updateStateByKey` + checkpointing

---

## Tech stack

- **AWS EMR** (Hadoop ecosystem runtime)
- **HDFS** (distributed storage)
- **Hadoop MapReduce** (Python streaming jobs)
- **Apache Pig** (ETL / analytics scripting)
- **Apache Spark Streaming** (Scala, stateful streaming)

---

## Architecture

![Architecture](docs/architecture.png)

**Data flow (high level):**
1. Data lands in **HDFS** (`/Input` or `hdfs:///input`)
2. **Batch jobs** run on EMR:
   - MapReduce → `/Output/...`
   - Pig → `/Output/...`
3. **Streaming job** monitors `hdfs:///input` and writes versioned outputs to `hdfs:///output`
4. Streaming state is stored via **checkpointing** (HDFS checkpoint directory)

---

## Repository structure

```text
UrbanRideIQ/
├── batch/
│   ├── mapreduce/
│   │   ├── task1/
│   │   │   ├── Task1-run.sh
│   │   │   ├── mapper.py
│   │   │   └── reducer.py
│   │   ├── task2/
│   │   │   ├── Task2-run.sh
│   │   │   ├── mapper.py
│   │   │   ├── reducer.py
│   │   │   └── initialization.txt
│   │   └── task3/
│   │       ├── Task3-run.sh
│   │       ├── join_mapper.py
│   │       ├── join_reducer.py
│   │       ├── count_mapper.py
│   │       ├── count_reducer.py
│   │       ├── sort_mapper.py
│   │       └── sort_reducer.py
│   │
│   └── pig/
│       ├── run.sh
│       ├── pipeline.pig
│       └── udf/
│           └── fare_band.py
│
├── streaming/
│   ├── build.sbt
│   ├── assembly.sbt
│   └── src/
│       └── main/
│           └── scala/
│               └── streaming/
│                   └── StreamingApp.scala
│
├── data/
│   └── sample/
│       ├── Trips.txt
│       ├── Taxis.txt
│       ├── Companies.txt
│       └── stream/
│           └── batch1.txt
│
├── docs/
│   ├── architecture.png
│   ├── pipeline.md
│   └── sample_outputs.md
│
├── README.md
└── .gitignore
                  
```
---

## Prerequisites
### AWS / EMR

* An EMR cluster with Hadoop + Pig + Spark installed (standard EMR stack)

* SSH access to the EMR master node

* HDFS configured and running

### Local (optional)

* You can develop locally, but execution is designed for EMR:

* Python 3.x (for Hadoop streaming scripts)

* Java 8/11 compatible with your EMR Spark distribution

* SBT (if building Spark Streaming jar locally)

---

## Quickstart (EMR)

The commands below are representative. Adjust paths to match your EMR environment and repo location.

1) SSH into EMR master
```code
ssh -i <your-key.pem> hadoop@<EMR-MASTER-DNS>
```
3) Put input data into HDFS
```code
hdfs dfs -mkdir -p /Input
hdfs dfs -put data/sample/Trips.txt /Input/Trips.txt
hdfs dfs -put data/sample/Taxis.txt /Input/Taxis.txt
hdfs dfs -put data/sample/Companies.txt /Input/Companies.txt
```
5) Run MapReduce batch jobs
```
cd mapreduce
bash Task1-run.sh
bash Task2-run.sh
bash Task3-run.sh
```


Verify outputs:

```code
hdfs dfs -ls /Output
hdfs dfs -cat /Output/Task1/part* | head
```

4) Run Pig pipeline
```code
cd ../pig
bash run.sh
```


Verify outputs:

```code
hdfs dfs -cat /Output/company_stats/part* | head
```

5) Run Spark Streaming job

Build / upload your jar (one-time per change), then submit:
```code
spark-submit \
  --class streaming.a3 \
  --master yarn \
  --deploy-mode client \
  streaming/target/scala-2.12/urbanrideiq-streaming.jar \
  hdfs:///input \
  hdfs:///output
```

To trigger streaming processing, drop new files into the monitored HDFS directory:
```code
hdfs dfs -mkdir -p /input
hdfs dfs -put data/sample/stream/batch1.txt /input/
```

---

## Outputs
### Batch outputs (examples)

* ``` /Output/Task1```  – MapReduce aggregated metrics

* ``` /Output/Task2```  – clustering / location outputs (if enabled)

* ``` /Output/clean_trips``` , ``` /Output/enriched_trips```, ``` /Output/company_stats``` – Pig ETL + KPI outputs

* ```/Output/fare_bands_by_company``` – Pig UDF-based bucketing output

### Streaming outputs (examples)

* ```hdfs:///output/task1-001```, ```task1-002```, ...

* ```hdfs:///output/task2-001```, ```task2-002```, ...

* ```hdfs:///output/task3-001```, ```task3-002```, ...

* Checkpoint directory: ```hdfs:///XXXXXXX/checkpoint``` (replace with your user id)

---

## Design notes (engineering decisions)

* Reproducibility: scripts delete/clean output directories before runs to avoid conflicts and ensure deterministic reruns.

* Scalability: MapReduce jobs are written to avoid loading full datasets in memory; reducers process data in streaming fashion.

* Combiner-friendly aggregation: Pig and MapReduce aggregation patterns are selected to reduce shuffle overhead where applicable.

* Streaming correctness: stateful computation uses checkpointing to ensure recovery and consistent state across micro-batches.

----

## Testing & validation

Recommended validation workflow:

1. Run on a small sample dataset (data/sample/) and verify output formatting.
2. Scale test with larger synthetic inputs to validate memory behavior and runtime.
3. Confirm output directory naming conventions and clean re-runs.
4. For streaming: validate behavior when no new files land (empty RDD handling) and when bursts occur.

---

## Roadmap / Future improvements

1. Replace HDFS “file arrival” ingestion with Kafka / Kinesis for real-time events
2. Upgrade Spark Streaming (DStreams) to Structured Streaming
3. Add a Delta Lake layer for incremental batch + streaming unification
4. Add CI checks (linting, formatting, unit tests for parsing/aggregation)
5. Add data quality checks (schema validation, anomaly detection on fares/distances)

----

## Contact

If you’d like to discuss design trade-offs (MapReduce vs Spark, batch vs streaming, cost/performance on EMR), feel free to reach out via LinkedIn or open an issue in this repo.
