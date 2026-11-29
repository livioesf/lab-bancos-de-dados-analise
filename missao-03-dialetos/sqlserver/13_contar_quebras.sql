SET NOCOUNT ON;
SELECT CAST(SUM(CAST(DATALENGTH(review_comment_message) - DATALENGTH(REPLACE(review_comment_message, CHAR(13), '')) AS BIGINT)) AS VARCHAR(20)) + '|' + CAST(SUM(CAST(DATALENGTH(review_comment_message) - DATALENGTH(REPLACE(review_comment_message, CHAR(10), '')) AS BIGINT)) AS VARCHAR(20)) FROM order_reviews;
GO
