-- Missao 03 (Oracle AI Database 26ai Free): consultas Q1 a Q7 adaptadas do PostgreSQL
-- Diferencas: FETCH FIRST n ROWS ONLY no lugar de LIMIT; TO_CHAR(data, 'YYYY-MM') no lugar de TO_CHAR(DATE_TRUNC(...));
-- SUM(CASE) no lugar de FILTER; GROUP BY precisa repetir a expressao (nao aceita GROUP BY 1); PROMPT no lugar de \echo.
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
SET FEEDBACK OFF
SET NUMWIDTH 15
COLUMN receita_total FORMAT 99999999990.00
COLUMN receita FORMAT 99999999990.00
COLUMN receita_itens FORMAT 99999999990.00
COLUMN ticket_medio FORMAT 99990.00
COLUMN pct_atrasados FORMAT 990.00
COLUMN pct_total FORMAT 990.00
COLUMN order_status FORMAT A15
COLUMN categoria FORMAT A25
COLUMN estado FORMAT A6
PROMPT === Q1. Pedidos por status ===
SELECT order_status, COUNT(*) AS pedidos FROM orders GROUP BY order_status ORDER BY pedidos DESC;
PROMPT === Q2. Receita total e numero de pedidos entregues ===
SELECT COUNT(DISTINCT o.order_id) AS pedidos, ROUND(SUM(p.payment_value), 2) AS receita_total
FROM orders o JOIN order_payments p ON p.order_id = o.order_id
WHERE o.order_status = 'delivered';
PROMPT === Q3. Ticket medio por pedido entregue ===
SELECT ROUND(AVG(total), 2) AS ticket_medio
FROM (
  SELECT o.order_id, SUM(p.payment_value) AS total
  FROM orders o JOIN order_payments p ON p.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY o.order_id
) t;
PROMPT === Q4. Pedidos e receita por mes ===
SELECT TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS mes,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(p.payment_value), 2) AS receita
FROM orders o JOIN order_payments p ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM')
ORDER BY mes;
PROMPT === Q5. Top 10 categorias por receita de itens ===
SELECT COALESCE(t.product_category_name_english, pr.product_category_name, 'sem_categoria') AS categoria,
       COUNT(*) AS itens,
       ROUND(SUM(i.price), 2) AS receita_itens
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
JOIN products pr ON pr.product_id = i.product_id
LEFT JOIN product_category_translation t ON t.product_category_name = pr.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(t.product_category_name_english, pr.product_category_name, 'sem_categoria')
ORDER BY receita_itens DESC
FETCH FIRST 10 ROWS ONLY;
PROMPT === Q6. Entregas atrasadas em relacao a data estimada ===
SELECT COUNT(*) AS entregues,
       SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS atrasados,
       ROUND(100 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_atrasados
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;
PROMPT === Q7. Top 10 estados por receita, com participacao e ranking ===
WITH r AS (
  SELECT c.customer_state AS estado, SUM(p.payment_value) AS receita
  FROM customers c
  JOIN orders o ON o.customer_id = c.customer_id
  JOIN order_payments p ON p.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_state
)
SELECT estado,
       ROUND(receita, 2) AS receita,
       ROUND(100 * receita / SUM(receita) OVER (), 2) AS pct_total,
       RANK() OVER (ORDER BY receita DESC) AS ranking
FROM r
ORDER BY ranking
FETCH FIRST 10 ROWS ONLY;
EXIT

