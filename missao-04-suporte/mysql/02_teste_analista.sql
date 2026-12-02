-- Missao 04 (MySQL 8.4): testes executados como analista (esperado: leitura funciona, escrita e DDL falham)
SELECT '=== T1. leitura (esperado: funciona) ===' AS teste;
SELECT COUNT(*) AS pedidos FROM orders;
SELECT '=== T2. INSERT (esperado: command denied) ===' AS teste;
INSERT INTO sellers (seller_id, seller_zip_code_prefix, seller_city, seller_state) VALUES ('teste', '00000', 'teste', 'SP');
SELECT '=== T3. UPDATE (esperado: command denied) ===' AS teste;
UPDATE orders SET order_status = 'canceled' WHERE order_id = 'x';
SELECT '=== T4. DELETE (esperado: command denied) ===' AS teste;
DELETE FROM order_payments WHERE order_id = 'x';
SELECT '=== T5. DROP TABLE (esperado: command denied) ===' AS teste;
DROP TABLE orders;
SELECT '=== T6. CREATE TABLE (esperado: command denied) ===' AS teste;
CREATE TABLE teste_analista (id INT);
SELECT '=== contagem de pedidos depois dos testes (esperado: 99441) ===' AS teste;
SELECT COUNT(*) AS pedidos FROM orders;
