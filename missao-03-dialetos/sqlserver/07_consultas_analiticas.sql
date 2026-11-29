-- Missao 03 (SQL Server 2022): consultas Q1 a Q7 adaptadas do PostgreSQL
-- Diferencas: TOP no lugar de LIMIT; CONVERT(CHAR(7), data, 23) no lugar de TO_CHAR/DATE_TRUNC; SUM(CASE) no lugar de FILTER;
-- GROUP BY precisa repetir a expressao (nao aceita GROUP BY 1); PRINT no lugar de \echo; GO separa os lotes.
SET NOCOUNT ON;
PRINT '=== Q1. Pedidos por status ===';
SELECT order_status, COUNT(*) AS pedidos FROM orders GROUP BY order_status ORDER BY pedidos DESC;
GO
PRINT '=== Q2. Receita total e numero de pedidos entregues ===';
SELECT COUNT(DISTINCT o.order_id) AS pedidos, ROUND(SUM(p.payment_value), 2) AS receita_total
FROM orders o JOIN order_payments p ON p.order_id = o.order_id
WHERE o.order_status = 'delivered';
GO
PRINT '=== Q3. Ticket medio por pedido entregue ===';
SELECT CAST(ROUND(AVG(total), 2) AS DECIMAL(10,2)) AS ticket_medio
FROM (
  SELECT o.order_id, SUM(p.payment_value) AS total
  FROM orders o JOIN order_payments p ON p.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY o.order_id
) t;
GO
PRINT '=== Q4. Pedidos e receita por mes ===';
SELECT CONVERT(CHAR(7), o.order_purchase_timestamp, 23) AS mes,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(p.payment_value), 2) AS receita
FROM orders o JOIN order_payments p ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY CONVERT(CHAR(7), o.order_purchase_timestamp, 23)
ORDER BY mes;
GO
PRINT '=== Q5. Top 10 categorias por receita de itens ===';
SELECT TOP 10 COALESCE(t.product_category_name_english, pr.product_category_name, 'sem_categoria') AS categoria,
       COUNT(*) AS itens,
       ROUND(SUM(i.price), 2) AS receita_itens
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
JOIN products pr ON pr.product_id = i.product_id
LEFT JOIN product_category_translation t ON t.product_category_name = pr.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(t.product_category_name_english, pr.product_category_name, 'sem_categoria')
ORDER BY receita_itens DESC;
GO
PRINT '=== Q6. Entregas atrasadas em relacao a data estimada ===';
SELECT COUNT(*) AS entregues,
       SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS atrasados,
       CAST(ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS DECIMAL(5,2)) AS pct_atrasados
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;
GO
PRINT '=== Q7. Top 10 estados por receita, com participacao e ranking ===';
WITH r AS (
  SELECT c.customer_state AS estado, SUM(p.payment_value) AS receita
  FROM customers c
  JOIN orders o ON o.customer_id = c.customer_id
  JOIN order_payments p ON p.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_state
)
SELECT TOP 10 estado,
       ROUND(receita, 2) AS receita,
       CAST(ROUND(100 * receita / SUM(receita) OVER (), 2) AS DECIMAL(6,2)) AS pct_total,
       RANK() OVER (ORDER BY receita DESC) AS ranking
FROM r
ORDER BY ranking;
GO
