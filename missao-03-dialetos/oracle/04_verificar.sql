-- Missao 03 (Oracle AI Database 26ai Free): verificacoes (contagens, acentos e totais de order_reviews)
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
SELECT 'customers' AS tabela, COUNT(*) AS linhas FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;
SELECT 'geo_a_til' AS teste, COUNT(*) AS linhas FROM geolocation WHERE geolocation_city LIKE '%' || UNISTR('\00E3') || '%'
UNION ALL SELECT 'geo_e_agudo', COUNT(*) FROM geolocation WHERE geolocation_city LIKE '%' || UNISTR('\00E9') || '%'
UNION ALL SELECT 'cli_a_til', COUNT(*) FROM customers WHERE customer_city LIKE '%' || UNISTR('\00E3') || '%'
UNION ALL SELECT 'ven_a_til', COUNT(*) FROM sellers WHERE seller_city LIKE '%' || UNISTR('\00E3') || '%'
UNION ALL SELECT 'rev_a_til', COUNT(*) FROM order_reviews WHERE review_comment_message LIKE '%' || UNISTR('\00E3') || '%'
UNION ALL SELECT 'rev_total', COUNT(*) FROM order_reviews
UNION ALL SELECT 'rev_titulo_nao_nulo', COUNT(review_comment_title) FROM order_reviews
UNION ALL SELECT 'rev_msg_nao_nula', COUNT(review_comment_message) FROM order_reviews;
SELECT COUNT(*) AS total, COUNT(review_comment_message) AS msg_nao_nula, COUNT(review_comment_title) AS titulo_nao_nulo, SUM(LENGTHB(review_comment_message)) AS bytes_msg, SUM(LENGTHB(review_comment_title)) AS bytes_titulo, SUM(review_score) AS soma_nota FROM order_reviews;
EXIT
