SET NOCOUNT ON;
SELECT 'geo_a_til' AS teste, COUNT(*) AS linhas FROM geolocation WHERE geolocation_city LIKE '%' + NCHAR(227) + '%'
UNION ALL SELECT 'geo_e_agudo', COUNT(*) FROM geolocation WHERE geolocation_city LIKE '%' + NCHAR(233) + '%'
UNION ALL SELECT 'cli_a_til', COUNT(*) FROM customers WHERE customer_city LIKE '%' + NCHAR(227) + '%'
UNION ALL SELECT 'ven_a_til', COUNT(*) FROM sellers WHERE seller_city LIKE '%' + NCHAR(227) + '%'
UNION ALL SELECT 'rev_a_til', COUNT(*) FROM order_reviews WHERE review_comment_message LIKE '%' + NCHAR(227) + '%'
UNION ALL SELECT 'rev_total', COUNT(*) FROM order_reviews
UNION ALL SELECT 'rev_titulo_nao_nulo', COUNT(review_comment_title) FROM order_reviews
UNION ALL SELECT 'rev_msg_nao_nula', COUNT(review_comment_message) FROM order_reviews;
GO
