SET NOCOUNT ON;
SELECT COUNT(*) AS total, COUNT(review_comment_message) AS msg_nao_nula, COUNT(review_comment_title) AS titulo_nao_nulo,
       SUM(CAST(DATALENGTH(review_comment_message) AS BIGINT)) AS bytes_msg,
       SUM(CAST(DATALENGTH(review_comment_title) AS BIGINT)) AS bytes_titulo,
       SUM(CAST(review_score AS BIGINT)) AS soma_nota
FROM order_reviews;
GO
