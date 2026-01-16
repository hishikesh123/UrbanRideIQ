# UrbanRideIQ – Data Pipeline

This repository consolidates three Big Data Processing stages into one coherent, portfolio-ready project:

- **Stage 1: Hadoop MapReduce (Python streaming jobs)**
- **Stage 2: Apache Pig (batch ETL + UDF)**
- **Stage 3: Spark Streaming (Scala, micro-batch monitoring + stateful aggregation)**

Even without an active AWS EMR environment, the repo is structured so reviewers can understand:
1) what each stage does,
2) how data flows end-to-end, and
3) how to reproduce execution in an EMR/Hadoop-compatible environment.

---

## 1) Data Sources (HDFS)

All stages assume datasets are placed on HDFS (paths are per assignment specs).

### Core datasets
- `Trips.txt`
- `Taxis.txt`
- `Companies.txt` (used in Pig enrichment)

> Note: In the portfolio repo, store only small samples under `data/sample/` (not full datasets).

---

## 2) Stage 1 — MapReduce (Batch Processing)

**Goal:** Implement scalable batch analytics using Hadoop Streaming (Python mapper/reducer + run scripts).

### What happens
- Parse `Trips.txt` line-by-line (streaming).
- Emit intermediate key/value pairs per task.
- Reduce phase aggregates stats and formats final outputs.

### Typical outputs
- Taxi/trip-type statistics (counts, min/max, averages)
- Drop-off clustering results (k-medoids / PAM)
- Company trip counts + sorting (where applicable)

**Artifacts in repo**
- `stages/01_mapreduce/src/mapper.py`
- `stages/01_mapreduce/src/reducer.py`
- `stages/01_mapreduce/run.sh` (or per-task scripts)

---

## 3) Stage 2 — Apache Pig (Batch ETL + Analytics)

**Goal:** Clean trips, enrich via joins, compute company-level aggregates, and extend Pig with a Python UDF.

### Pipeline steps (logical)
1. **Load** (`PigStorage('\t')`) with schemas
2. **Clean trips**
   - remove missing required fields
   - remove invalid/outlier trips
3. **Join + enrich**
   - `clean_trips ⨝ taxis ⨝ companies`
4. **Aggregate**
   - per `(company_id, company_name)`:
     - trip_count, total_distance_km, avg_distance_km, avg_fare
5. **UDF fare banding**
   - `fare_band.py`: LOW / MID / HIGH
   - aggregate fare-band counts per company

### Output locations (HDFS)
- `/Output/clean_trips`
- `/Output/enriched_trips`
- `/Output/company_stats`
- `/Output/fare_bands_by_company`

**Artifacts in repo**
- `stages/02_pig/a2.pig`
- `stages/02_pig/fare_band.py`
- `stages/02_pig/run.sh`

---

## 4) Stage 3 — Spark Streaming (Real-Time Monitoring)

**Goal:** Monitor an HDFS directory and compute streaming text analytics at a **3-second** batch interval.

### Dataflow (single Scala object)
Task 1 → Task 2 → Task 3, all defined in one Scala object, producing outputs after each task.

1. **Task 1:** word frequency per micro-batch
2. **Task 2:** co-occurrence frequency per micro-batch (line-based co-occurrence)
3. **Task 3:** cumulative co-occurrence with `updateStateByKey`

### Operational expectations
- Monitored input directory: `hdfs:///input`
- Output directory: `hdfs:///output`
- Output naming: `task1-001`, `task2-001`, `task3-001`, … (sequence suffix)

**Artifacts in repo**
- `stages/03_spark_streaming/src/main/scala/streaming/a3.scala`
- `stages/03_spark_streaming/build.sbt` (or Maven `pom.xml`)
- `stages/03_spark_streaming/README.md` (how to build jar + spark-submit example)

---

## 5) End-to-End Story (for Recruiters)

This repo demonstrates a progression of big data capability:

- **MapReduce:** low-level distributed batch computation (explicit map/shuffle/reduce)
- **Pig:** declarative ETL and analytics (cleaning, joins, aggregations, UDF extension)
- **Spark Streaming:** near-real-time analytics with stateful updates and checkpoints

The unifying theme is: **turn raw trip data into actionable operational insights** using multiple distributed paradigms.

---

## 6) Reproducibility Without AWS (Portfolio Mode)

Because EMR access is not assumed:
- include `data/sample/` inputs (tiny)
- include `outputs/sample/` expected outputs
- include `docs/screenshots/` (optional) showing successful HDFS runs from when you had access
- keep `run.sh` scripts intact so the project is runnable on any Hadoop-compatible cluster.

---

## 7) Where to Look Next

- `docs/architecture.png` — high-level architecture & pipeline flow
- `stages/` — each stage is isolated, but consistently documented
- Top-level `README.md` — quickstart and project narrative

