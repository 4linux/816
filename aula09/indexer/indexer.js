import { Kafka } from "kafkajs";
import { Client } from "@elastic/elasticsearch";

const brokers = (process.env.KAFKA_BOOTSTRAP_SERVERS || "").split(",").filter(Boolean);
const topic = process.env.TOPIC || "orders.enriched.v1";
const groupId = process.env.GROUP_ID || "es-indexer-v1";

const esUrl = process.env.ES_URL || "http://es:9200";
const esIndex = process.env.ES_INDEX || "orders-enriched-v1";

if (brokers.length === 0) {
  console.error("KAFKA_BOOTSTRAP_SERVERS vazio.");
  process.exit(1);
}

const kafka = new Kafka({ clientId: "es-indexer", brokers });
const consumer = kafka.consumer({ groupId });

const es = new Client({ node: esUrl });

function safeJson(v) {
  try { return JSON.parse(v); } catch { return null; }
}

(async () => {
  await consumer.connect();
  await consumer.subscribe({ topic, fromBeginning: true });

  console.log(`Consumindo ${topic} e indexando em ${esIndex} (${esUrl})...`);

  await consumer.run({
    eachMessage: async ({ message }) => {
      const value = message.value?.toString() || "";
      const doc = safeJson(value);
      if (!doc) return;

      doc.ingestedAt = new Date().toISOString();

      const id = doc.orderId || undefined;

      await es.index({
        index: esIndex,
        id,
        document: doc
      });
    }
  });
})();
