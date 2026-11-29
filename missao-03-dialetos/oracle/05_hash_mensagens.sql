-- Missao 03 (Oracle AI Database 26ai Free): MD5 de cada mensagem de order_reviews, para comparar com o PostgreSQL
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET PAGESIZE 0
SET FEEDBACK OFF
SET HEADING OFF
SET LINESIZE 1000
SELECT review_id || '|' || order_id || '|' || RAWTOHEX(STANDARD_HASH(review_comment_message, 'MD5')) || '|' || LENGTHB(review_comment_message) FROM order_reviews WHERE review_comment_message IS NOT NULL;
EXIT

