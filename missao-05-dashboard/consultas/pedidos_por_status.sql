-- Pergunta: qual a situacao dos pedidos?
SELECT order_status AS status, COUNT(*) AS pedidos FROM orders GROUP BY order_status ORDER BY pedidos DESC;
