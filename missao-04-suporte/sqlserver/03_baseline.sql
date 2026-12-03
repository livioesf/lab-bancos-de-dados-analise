-- Missao 04 (SQL Server 2022): baseline de order_reviews e das chaves estrangeiras (esperado: 6)
SET NOCOUNT ON;
SELECT COUNT(*) AS linhas, SUM(CAST(DATALENGTH(review_comment_message) AS BIGINT)) AS bytes_msg, SUM(CAST(review_score AS BIGINT)) AS soma_nota FROM order_reviews;
GO
SELECT COUNT(*) AS chaves_estrangeiras FROM sys.foreign_keys;
GO
