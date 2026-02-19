# Capstone — Pedidos e Estoque (Kafka)

## Arquitetura (EDA)
- orders-api -> orders.v1 -> status-api (group status-api-v1) -> order_status.v1
- Key esperada: orderId (ordenação por pedido)

## HA (padrão do curso)
- RF=3 nos tópicos críticos
- min.insync.replicas=2
- tolera 1 broker down (com retries/rebalance)

## Tópicos “produção” (padrões)
- order_status.current.v1 (compact + key=orderId)
- orders.retry.5s.v1 (retenção curta)
- orders.dlq.v1 (retenção 7 dias)

## SLOs (curso)
- URP = 0 (ISR cheio)
- Offline partitions = 0
- Lag status-api-v1 < 1000 (carga normal)
- Cluster tolera 1 broker down

## Runbook rápido (primeiros comandos)
1) quorum (KRaft): kafka-metadata-quorum describe --status
2) saúde de replicação: kafka-topics --describe (ISR)
3) lag: kafka-consumer-groups --describe
4) logs app: docker logs orders-api / status-api
5) logs kafka: journalctl -u kafka
