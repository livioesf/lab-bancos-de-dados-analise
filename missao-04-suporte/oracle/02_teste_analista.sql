-- Missao 04 (Oracle 26ai Free): testes executados como analista (esperado: leitura funciona, escrita e DDL falham com ORA-01031)
CONNECT analista/"__APWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
PROMPT === T1. leitura (esperado: funciona) ===
SELECT COUNT(*) AS pedidos FROM olist.orders;
PROMPT === T2. INSERT (esperado: ORA-01031) ===
INSERT INTO olist.sellers (seller_id, seller_zip_code_prefix, seller_city, seller_state) VALUES ('teste', '00000', 'teste', 'SP');
PROMPT === T3. UPDATE (esperado: ORA-01031) ===
UPDATE olist.orders SET order_status = 'canceled' WHERE order_id = 'x';
PROMPT === T4. DELETE (esperado: ORA-01031) ===
DELETE FROM olist.order_payments WHERE order_id = 'x';
PROMPT === T5. DROP TABLE (esperado: ORA-01031) ===
DROP TABLE olist.orders;
PROMPT === T6. CREATE TABLE (esperado: ORA-01031) ===
CREATE TABLE teste_analista (id NUMBER);
PROMPT === contagem de pedidos depois dos testes (esperado: 99441) ===
SELECT COUNT(*) AS pedidos FROM olist.orders;
EXIT
