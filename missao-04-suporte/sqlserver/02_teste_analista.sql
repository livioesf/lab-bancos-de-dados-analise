-- Missao 04 (SQL Server 2022): testes executados como analista (esperado: leitura funciona, escrita e DDL falham)
SET NOCOUNT ON;
PRINT '=== T1. leitura (esperado: funciona) ===';
SELECT COUNT(*) AS pedidos FROM orders;
GO
PRINT '=== T2. INSERT (esperado: permission denied) ===';
INSERT INTO sellers (seller_id, seller_zip_code_prefix, seller_city, seller_state) VALUES ('teste', '00000', 'teste', 'SP');
GO
PRINT '=== T3. UPDATE (esperado: permission denied) ===';
UPDATE orders SET order_status = 'canceled' WHERE order_id = 'x';
GO
PRINT '=== T4. DELETE (esperado: permission denied) ===';
DELETE FROM order_payments WHERE order_id = 'x';
GO
PRINT '=== T5. DROP TABLE (esperado: sem permissao) ===';
DROP TABLE orders;
GO
PRINT '=== T6. CREATE TABLE (esperado: permission denied) ===';
CREATE TABLE teste_analista (id INT);
GO
PRINT '=== contagem de pedidos depois dos testes (esperado: 99441) ===';
SELECT COUNT(*) AS pedidos FROM orders;
GO
