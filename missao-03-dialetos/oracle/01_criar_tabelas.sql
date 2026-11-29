-- Missao 03 (Oracle AI Database 26ai Free): esquema do banco Olist no usuario olist
-- Diferencas em relacao ao PostgreSQL: VARCHAR2 e NUMBER no lugar de TEXT, INTEGER e NUMERIC; TIMESTAMP(0) para data e hora;
-- BINARY_DOUBLE para double; o Oracle trata texto vazio como NULL; cada DDL confirma sozinha (sem transacao).
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
CREATE TABLE customers (
  customer_id VARCHAR2(32) NOT NULL PRIMARY KEY,
  customer_unique_id VARCHAR2(32) NOT NULL,
  customer_zip_code_prefix VARCHAR2(5),
  customer_city VARCHAR2(200),
  customer_state CHAR(2)
);
CREATE TABLE sellers (
  seller_id VARCHAR2(32) NOT NULL PRIMARY KEY,
  seller_zip_code_prefix VARCHAR2(5),
  seller_city VARCHAR2(200),
  seller_state CHAR(2)
);
CREATE TABLE geolocation (
  geolocation_zip_code_prefix VARCHAR2(5),
  geolocation_lat BINARY_DOUBLE,
  geolocation_lng BINARY_DOUBLE,
  geolocation_city VARCHAR2(200),
  geolocation_state CHAR(2)
);
CREATE TABLE product_category_translation (
  product_category_name VARCHAR2(100) NOT NULL PRIMARY KEY,
  product_category_name_english VARCHAR2(100) NOT NULL
);
CREATE TABLE products (
  product_id VARCHAR2(32) NOT NULL PRIMARY KEY,
  product_category_name VARCHAR2(100),
  product_name_length NUMBER(10),
  product_description_length NUMBER(10),
  product_photos_qty NUMBER(10),
  product_weight_g NUMBER(10),
  product_length_cm NUMBER(10),
  product_height_cm NUMBER(10),
  product_width_cm NUMBER(10)
);
CREATE TABLE orders (
  order_id VARCHAR2(32) NOT NULL PRIMARY KEY,
  customer_id VARCHAR2(32) NOT NULL,
  order_status VARCHAR2(20) NOT NULL,
  order_purchase_timestamp TIMESTAMP(0),
  order_approved_at TIMESTAMP(0),
  order_delivered_carrier_date TIMESTAMP(0),
  order_delivered_customer_date TIMESTAMP(0),
  order_estimated_delivery_date TIMESTAMP(0)
);
CREATE TABLE order_items (
  order_id VARCHAR2(32) NOT NULL,
  order_item_id NUMBER(10) NOT NULL,
  product_id VARCHAR2(32) NOT NULL,
  seller_id VARCHAR2(32) NOT NULL,
  shipping_limit_date TIMESTAMP(0),
  price NUMBER(10,2),
  freight_value NUMBER(10,2),
  PRIMARY KEY (order_id, order_item_id)
);
CREATE TABLE order_payments (
  order_id VARCHAR2(32) NOT NULL,
  payment_sequential NUMBER(10) NOT NULL,
  payment_type VARCHAR2(20),
  payment_installments NUMBER(10),
  payment_value NUMBER(10,2),
  PRIMARY KEY (order_id, payment_sequential)
);
CREATE TABLE order_reviews (
  review_id VARCHAR2(32) NOT NULL,
  order_id VARCHAR2(32) NOT NULL,
  review_score NUMBER(1),
  review_comment_title VARCHAR2(4000),
  review_comment_message VARCHAR2(4000),
  review_creation_date TIMESTAMP(0),
  review_answer_timestamp TIMESTAMP(0)
);
EXIT
