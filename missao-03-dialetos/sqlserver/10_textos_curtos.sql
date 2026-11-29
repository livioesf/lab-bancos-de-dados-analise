SET NOCOUNT ON;
SELECT 'm|' + CONVERT(VARCHAR(60), CONVERT(VARBINARY(20), review_comment_message), 2) + '|' + CAST(COUNT(*) AS VARCHAR(12))
FROM order_reviews WHERE review_comment_message IS NOT NULL AND DATALENGTH(review_comment_message) <= 8
GROUP BY CONVERT(VARBINARY(20), review_comment_message)
UNION ALL
SELECT 't|' + CONVERT(VARCHAR(60), CONVERT(VARBINARY(20), review_comment_title), 2) + '|' + CAST(COUNT(*) AS VARCHAR(12))
FROM order_reviews WHERE review_comment_title IS NOT NULL AND DATALENGTH(review_comment_title) <= 8
GROUP BY CONVERT(VARBINARY(20), review_comment_title);
GO
