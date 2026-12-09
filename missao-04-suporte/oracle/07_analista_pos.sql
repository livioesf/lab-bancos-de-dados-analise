-- Missao 04 (Oracle 26ai Free): o analista le o schema restaurado?
CONNECT analista/"__APWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SELECT COUNT(*) AS linhas_vistas_pelo_analista FROM olist.order_reviews;
EXIT
