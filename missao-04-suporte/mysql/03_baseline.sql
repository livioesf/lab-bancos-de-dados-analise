-- Missao 04 (MySQL 8.4): baseline de order_reviews e das chaves estrangeiras (esperado: 6)
SELECT COUNT(*) AS linhas, SUM(LENGTH(review_comment_message)) AS bytes_msg, SUM(review_score) AS soma_nota FROM order_reviews;
SELECT COUNT(*) AS chaves_estrangeiras FROM information_schema.referential_constraints WHERE constraint_schema = 'olist';
