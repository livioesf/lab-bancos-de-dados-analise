-- Pergunta: que percentual das entregas chegou depois da data estimada?
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) AS pct_atrasados
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;
