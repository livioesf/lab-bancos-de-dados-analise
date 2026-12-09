-- Missao 04 (Oracle 26ai Free): baseline de order_reviews e das chaves estrangeiras (esperado: 6)
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
SELECT COUNT(*) AS linhas, SUM(LENGTHB(review_comment_message)) AS bytes_msg, SUM(review_score) AS soma_nota FROM order_reviews;
SELECT COUNT(*) AS chaves_estrangeiras FROM user_constraints WHERE constraint_type = 'R';
EXIT
