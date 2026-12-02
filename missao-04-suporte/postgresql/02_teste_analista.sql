-- Missao 04 (PostgreSQL 16): testes executados como analista (esperado: leitura funciona, escrita e DDL falham)
\echo '=== T1. leitura de tabela (esperado: funciona) ==='
SELECT COUNT(*) AS pedidos FROM orders;
\echo '=== T2. leitura de view (esperado: funciona) ==='
SELECT * FROM vw_receita_por_estado ORDER BY ranking LIMIT 3;
\echo '=== T3. INSERT (esperado: permission denied) ==='
INSERT INTO sellers (seller_id, seller_zip_code_prefix, seller_city, seller_state) VALUES ('teste', '00000', 'teste', 'SP');
\echo '=== T4. UPDATE (esperado: permission denied) ==='
UPDATE orders SET order_status = 'canceled' WHERE order_id = 'x';
\echo '=== T5. DELETE (esperado: permission denied) ==='
DELETE FROM order_payments WHERE order_id = 'x';
\echo '=== T6. DROP TABLE (esperado: must be owner) ==='
DROP TABLE orders;
\echo '=== T7. CREATE TABLE (esperado: permission denied for schema public) ==='
CREATE TABLE teste_analista (id integer);
\echo '=== contagem de pedidos depois dos testes (esperado: 99441) ==='
SELECT COUNT(*) FROM orders;
