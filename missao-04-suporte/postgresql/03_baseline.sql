\echo '--- order_reviews: linhas, bytes das mensagens, soma das notas e estrutura ---'
SELECT COUNT(*) AS linhas, SUM(octet_length(review_comment_message)) AS bytes_msg, SUM(review_score) AS soma_nota FROM order_reviews;
\d order_reviews
