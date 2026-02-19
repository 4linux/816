# Mapa Operacional — Pedidos e Estoque

## Fluxo
orders-api -> orders.v1 -> status-api (group status-api-v1) -> order_status.v1

## Keys
- orders.v1: key esperada = orderId (ordenação por pedido)
- order_status.v1: key esperada = orderId

## HA (curso)
- RF=3 (tópicos críticos)
- minISR=2
- tolera 1 broker down (com retries/rebalance)

## SLOs (curso / lab)
- URP = 0 (ISR cheio)
- Offline partitions = 0
- Lag do status-api-v1 < 1000 (carga normal)
