-- Missao 03 (SQL Server 2022): diagnostico das diferencas restantes em relacao ao PostgreSQL
SET NOCOUNT ON;
PRINT 'D1. vendedores com a til (comparacao sensivel a maiuscula)';
SELECT seller_id, seller_city, CONVERT(VARBINARY(100), seller_city) AS bytes_hex FROM sellers WHERE seller_city COLLATE Latin1_General_100_CS_AS_SC_UTF8 LIKE '%' + NCHAR(227) + '%';
GO
PRINT 'D2. tamanhos curtos (ate 3 caracteres) dos textos nao nulos das avaliacoes';
SELECT 'msg' AS campo, LEN(review_comment_message + 'x') - 1 AS tamanho, COUNT(*) AS linhas FROM order_reviews WHERE review_comment_message IS NOT NULL AND LEN(review_comment_message + 'x') - 1 <= 3 GROUP BY LEN(review_comment_message + 'x') - 1
UNION ALL
SELECT 'titulo', LEN(review_comment_title + 'x') - 1, COUNT(*) FROM order_reviews WHERE review_comment_title IS NOT NULL AND LEN(review_comment_title + 'x') - 1 <= 3 GROUP BY LEN(review_comment_title + 'x') - 1
ORDER BY 1, 2;
GO
