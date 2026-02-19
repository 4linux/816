from pyspark.sql import SparkSession
from pyspark.sql.functions import (
    col, expr, window, get_json_object, coalesce, to_timestamp
)

KAFKA_BOOTSTRAP = "10.1.0.11:9092,10.1.0.12:9092,10.1.0.13:9092"
TOPIC_IN = "orders.enriched.v1"
TOPIC_OUT = "spark.metrics.stockstatus_per_minute.v1"

spark = (
    SparkSession.builder
    .appName("kafka-to-kafka-stockstatus-per-minute")
    .getOrCreate()
)

spark.sparkContext.setLogLevel("WARN")

raw = (
    spark.readStream
    .format("kafka")
    .option("kafka.bootstrap.servers", KAFKA_BOOTSTRAP)
    .option("subscribe", TOPIC_IN)
    .option("startingOffsets", "earliest")
    .load()
)

# 1) Pega stockStatus do JSON (pode vir como STOCKSTATUS ou stockStatus)
# 2) Define event_time como timestamp do Kafka record (raw.timestamp)
events = raw.select(
    coalesce(
        get_json_object(col("value").cast("string"), "$.stockStatus"),
        get_json_object(col("value").cast("string"), "$.STOCKSTATUS")
    ).alias("stockStatus"),
    col("timestamp").alias("event_time")  # <- aqui está a correção
).where("stockStatus IS NOT NULL")

# Janela de 1 minuto por stockStatus
agg = (
    events
    .groupBy(
        window(col("event_time"), "1 minute").alias("w"),
        col("stockStatus")
    )
    .count()
    .select(
        col("stockStatus").alias("stockStatus"),
        col("w.start").alias("window_start"),
        col("count").alias("total")
    )
)

# Envia como JSON no value
out = agg.selectExpr(
    "CAST(NULL AS STRING) AS key",
    "to_json(named_struct('stockStatus', stockStatus, 'window_start', window_start, 'total', total)) AS value"
)

query = (
    out.writeStream
    .format("kafka")
    .option("kafka.bootstrap.servers", KAFKA_BOOTSTRAP)
    .option("topic", TOPIC_OUT)
    .option("checkpointLocation", "/tmp/spark-checkpoints/stockstatus_per_minute_v1")
    .outputMode("update")
    .start()
)

query.awaitTermination()
