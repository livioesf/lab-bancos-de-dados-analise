-- Missao 03 (Oracle AI Database 26ai Free): carga dos CSV por tabelas externas (ORACLE_LOADER) e INSERT ... SELECT
-- Cada tabela externa le o CSV de /dados (diretorio dados_dir); NOTRIM preserva espacos; RTRIM(..., CHR(13)) remove o retorno de carro de arquivos CRLF.
-- order_reviews le um arquivo intermediario (delimitadores <|> e <#>; quebras de linha dentro das aspas viram <CR> e <LF>).
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
CREATE TABLE ext_customers (customer_id VARCHAR2(4000), customer_unique_id VARCHAR2(4000), customer_zip_code_prefix VARCHAR2(4000), customer_city VARCHAR2(4000), customer_state VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_customers_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_sellers (seller_id VARCHAR2(4000), seller_zip_code_prefix VARCHAR2(4000), seller_city VARCHAR2(4000), seller_state VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_sellers_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_geolocation (geolocation_zip_code_prefix VARCHAR2(4000), geolocation_lat VARCHAR2(4000), geolocation_lng VARCHAR2(4000), geolocation_city VARCHAR2(4000), geolocation_state VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_geolocation_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_translation (product_category_name VARCHAR2(4000), product_category_name_english VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('product_category_name_translation.csv')) REJECT LIMIT 0;
CREATE TABLE ext_products (product_id VARCHAR2(4000), product_category_name VARCHAR2(4000), product_name_length VARCHAR2(4000), product_description_length VARCHAR2(4000), product_photos_qty VARCHAR2(4000), product_weight_g VARCHAR2(4000), product_length_cm VARCHAR2(4000), product_height_cm VARCHAR2(4000), product_width_cm VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_products_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_orders (order_id VARCHAR2(4000), customer_id VARCHAR2(4000), order_status VARCHAR2(4000), order_purchase_timestamp VARCHAR2(4000), order_approved_at VARCHAR2(4000), order_delivered_carrier_date VARCHAR2(4000), order_delivered_customer_date VARCHAR2(4000), order_estimated_delivery_date VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_orders_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_order_items (order_id VARCHAR2(4000), order_item_id VARCHAR2(4000), product_id VARCHAR2(4000), seller_id VARCHAR2(4000), shipping_limit_date VARCHAR2(4000), price VARCHAR2(4000), freight_value VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_order_items_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_order_payments (order_id VARCHAR2(4000), payment_sequential VARCHAR2(4000), payment_type VARCHAR2(4000), payment_installments VARCHAR2(4000), payment_value VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1 FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL)
  LOCATION ('olist_order_payments_dataset.csv')) REJECT LIMIT 0;
CREATE TABLE ext_reviews (review_id VARCHAR2(4000), order_id VARCHAR2(4000), review_score VARCHAR2(4000), review_comment_title VARCHAR2(4000), review_comment_message VARCHAR2(4000), review_creation_date VARCHAR2(4000), review_answer_timestamp VARCHAR2(4000))
ORGANIZATION EXTERNAL (TYPE ORACLE_LOADER DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (RECORDS DELIMITED BY '<#>' NOBADFILE NODISCARDFILE NOLOGFILE FIELDS TERMINATED BY '<|>' NOTRIM MISSING FIELD VALUES ARE NULL
    (review_id CHAR(32), order_id CHAR(32), review_score CHAR(10), review_comment_title CHAR(4000), review_comment_message CHAR(4000), review_creation_date CHAR(30), review_answer_timestamp CHAR(30)))
  LOCATION ('reviews_intermediario.tmp')) REJECT LIMIT 0;
INSERT /*+ APPEND */ INTO customers SELECT customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, RTRIM(customer_state, CHR(13)) FROM ext_customers;
COMMIT;
INSERT /*+ APPEND */ INTO sellers SELECT seller_id, seller_zip_code_prefix, seller_city, RTRIM(seller_state, CHR(13)) FROM ext_sellers;
COMMIT;
INSERT /*+ APPEND */ INTO geolocation SELECT geolocation_zip_code_prefix, TO_BINARY_DOUBLE(geolocation_lat), TO_BINARY_DOUBLE(geolocation_lng), geolocation_city, RTRIM(geolocation_state, CHR(13)) FROM ext_geolocation;
COMMIT;
INSERT /*+ APPEND */ INTO product_category_translation SELECT product_category_name, RTRIM(product_category_name_english, CHR(13)) FROM ext_translation;
COMMIT;
INSERT /*+ APPEND */ INTO products SELECT product_id, product_category_name, TO_NUMBER(product_name_length), TO_NUMBER(product_description_length), TO_NUMBER(product_photos_qty), TO_NUMBER(product_weight_g), TO_NUMBER(product_length_cm), TO_NUMBER(product_height_cm), TO_NUMBER(RTRIM(product_width_cm, CHR(13))) FROM ext_products;
COMMIT;
INSERT /*+ APPEND */ INTO orders SELECT order_id, customer_id, order_status, TO_TIMESTAMP(order_purchase_timestamp, 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP(order_approved_at, 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP(order_delivered_carrier_date, 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP(order_delivered_customer_date, 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP(RTRIM(order_estimated_delivery_date, CHR(13)), 'YYYY-MM-DD HH24:MI:SS') FROM ext_orders;
COMMIT;
INSERT /*+ APPEND */ INTO order_items SELECT order_id, TO_NUMBER(order_item_id), product_id, seller_id, TO_TIMESTAMP(shipping_limit_date, 'YYYY-MM-DD HH24:MI:SS'), TO_NUMBER(price, '9999999999.99'), TO_NUMBER(RTRIM(freight_value, CHR(13)), '9999999999.99') FROM ext_order_items;
COMMIT;
INSERT /*+ APPEND */ INTO order_payments SELECT order_id, TO_NUMBER(payment_sequential), payment_type, TO_NUMBER(payment_installments), TO_NUMBER(RTRIM(payment_value, CHR(13)), '9999999999.99') FROM ext_order_payments;
COMMIT;
INSERT /*+ APPEND */ INTO order_reviews SELECT review_id, order_id, TO_NUMBER(review_score), REPLACE(REPLACE(review_comment_title, '<CR>', CHR(13)), '<LF>', CHR(10)), REPLACE(REPLACE(review_comment_message, '<CR>', CHR(13)), '<LF>', CHR(10)), TO_TIMESTAMP(review_creation_date, 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP(review_answer_timestamp, 'YYYY-MM-DD HH24:MI:SS') FROM ext_reviews;
COMMIT;
DROP TABLE ext_customers;
DROP TABLE ext_sellers;
DROP TABLE ext_geolocation;
DROP TABLE ext_translation;
DROP TABLE ext_products;
DROP TABLE ext_orders;
DROP TABLE ext_order_items;
DROP TABLE ext_order_payments;
DROP TABLE ext_reviews;
EXIT
