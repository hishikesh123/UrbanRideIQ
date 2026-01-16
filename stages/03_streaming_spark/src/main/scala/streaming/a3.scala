package streaming

import org.apache.spark.SparkConf
import org.apache.spark.streaming.{Seconds, StreamingContext}
import org.apache.spark.streaming.dstream.DStream
import scala.collection.Seq

object a3 {
  def main(args: Array[String]): Unit = {
    if (args.length < 2) {
      System.err.println("Usage: a3 <inputDir> <outputDir>")
      System.exit(1)
    }

    val inputDir  = args(0)
    val outputDir = args(1)

    val conf = new SparkConf().setAppName("HDFS Monitoring via Spark Streaming")
    val ssc  = new StreamingContext(conf, Seconds(3))

    // checkpoint for Task 3
    ssc.checkpoint("/s4031214/checkpoint")

    // read stream
    val lines: DStream[String] = ssc.textFileStream(inputDir)

    /** ---------------- Task 1: word frequency ---------------- */
    val words = lines.flatMap(_.split("\\s+"))
      .map(_.trim.toLowerCase)
      .filter(w => w.matches("^[a-z]{3,}$"))

    val wordCounts = words.map((_, 1)).reduceByKey(_ + _)

    var batch1 = 1
    wordCounts.foreachRDD { rdd =>
      if (!rdd.isEmpty()) {
        val path = f"$outputDir/task1-$batch1%03d"
        rdd.saveAsTextFile(path)
        batch1 += 1
      }
    }

    /** ---------------- Task 2: Word Co-occurrence ---------------- */
    val cooccur = lines.flatMap { line =>
      val cleanWords = line
        .split("\\s+")
        .map(_.trim.toLowerCase)
        .filter(_.matches("^[a-z]{3,}$"))

      // Generate all (w1, w2) pairs including self and both directions
      for {
        i <- cleanWords.indices
        j <- cleanWords.indices
        if i != j
      } yield ((cleanWords(i), cleanWords(j)), 1)
    }.reduceByKey(_ + _)

    var batch2 = 1
    cooccur.foreachRDD { rdd =>
      if (!rdd.isEmpty()) {
        val path = f"$outputDir/task2-$batch2%03d"
        println(s"Saving co-occurrence results to: $path")
        rdd.saveAsTextFile(path)
        batch2 += 1
      }
    }

    /** ---------------- Task 3: Cumulative Co-occurrence ---------------- */
    @transient @volatile var hasNewDataThisBatch = false

    // 1) Mark when the current batch actually had new pairs from Task 2
    cooccur.foreachRDD { rdd =>
      hasNewDataThisBatch = !rdd.isEmpty()
    }

    // 2) Maintain cumulative state
    val updateFunc: (Seq[Int], Option[Int]) => Option[Int] =
      (newVals, state) => Some(state.getOrElse(0) + newVals.sum)

    val cumulative = cooccur.updateStateByKey[Int](updateFunc)

    var batch3 = 1

    // 3) Save cumulative ONLY if Task 2 had data this batch
    cumulative.foreachRDD { rdd =>
      if (hasNewDataThisBatch && !rdd.isEmpty()) {
        val path = f"$outputDir/task3-$batch3%03d"
        println(s"[POSTGRAD] Saving cumulative co-occurrence for batch $batch3 -> $path")
        rdd.saveAsTextFile(path)
        batch3 += 1
      } else {
        println("[POSTGRAD] No new files this batch — skipping Task 3 output.")
      }
    }

    ssc.start()
    ssc.awaitTermination()
  }
}
