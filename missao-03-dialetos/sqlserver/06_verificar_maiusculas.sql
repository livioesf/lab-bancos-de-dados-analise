SET NOCOUNT ON;
SELECT 'ven_a_til_sensivel_a_maiuscula' AS teste, COUNT(*) AS linhas FROM sellers WHERE seller_city COLLATE Latin1_General_100_CS_AS_SC_UTF8 LIKE '%' + NCHAR(227) + '%'
UNION ALL SELECT 'rev_a_til_sensivel_a_maiuscula', COUNT(*) FROM order_reviews WHERE review_comment_message COLLATE Latin1_General_100_CS_AS_SC_UTF8 LIKE '%' + NCHAR(227) + '%';
GO
