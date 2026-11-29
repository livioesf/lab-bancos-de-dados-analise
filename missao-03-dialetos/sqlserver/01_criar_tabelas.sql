-- Missao 03 (SQL Server 2022): esquema do banco Olist
-- Diferencas em relacao ao PostgreSQL: VARCHAR para texto, DATETIME2 para data e hora, FLOAT no lugar de DOUBLE PRECISION; banco com collation UTF-8 (VARCHAR guarda UTF-8);
-- lotes terminam com GO (comando do sqlcmd, nao e SQL).

CREATE TABLE customers (
  customer_id VARCHAR(32) NOT NULL PRIMARY KEY,
  customer_unique_id VARCHAR(32) NOT NULL,
  customer_zip_code_prefix VARCHAR(5) NULL,
  customer_city VARCHAR(200) NULL,
  customer_state CHAR(2) NULL
);

CREATE TABLE sellers (
  seller_id VARCHAR(32) NOT NULL PRIMARY KEY,
  seller_zip_code_prefix VARCHAR(5) NULL,
  seller_city VARCHAR(200) NULL,
  seller_state CHAR(2) NULL
);

CREATE TABLE geolocation (
  geolocation_zip_code_prefix VARCHAR(5) NULL,
  geolocation_lat FLOAT NULL,
  geolocation_lng FLOAT NULL,
  geolocation_city VARCHAR(200) NULL,
  geolocation_state CHAR(2) NULL
);

CREATE TABLE product_category_translation (
  product_category_name VARCHAR(100) NOT NULL PRIMARY KEY,
  product_category_name_english VARCHAR(100) NOT NULL
);

CREATE TABLE products (
  product_id VARCHAR(32) NOT NULL PRIMARY KEY,
  product_category_name VARCHAR(100) NULL,
  product_name_length INT NULL,
  product_description_length INT NULL,
  product_photos_qty INT NULL,
  product_weight_g INT NULL,
  product_length_cm INT NULL,
  product_height_cm INT NULL,
  product_width_cm INT NULL
);

CREATE TABLE orders (
  order_id VARCHAR(32) NOT NULL PRIMARY KEY,
  customer_id VARCHAR(32) NOT NULL,
  order_status VARCHAR(20) NOT NULL,
  order_purchase_timestamp DATETIME2(0) NULL,
  order_approved_at DATETIME2(0) NULL,
  order_delivered_carrier_date DATETIME2(0) NULL,
  order_delivered_customer_date DATETIME2(0) NULL,
  order_estimated_delivery_date DATETIME2(0) NULL
);

CREATE TABLE order_items (
  order_id VARCHAR(32) NOT NULL,
  order_item_id INT NOT NULL,
  product_id VARCHAR(32) NOT NULL,
  seller_id VARCHAR(32) NOT NULL,
  shipping_limit_date DATETIME2(0) NULL,
  price DECIMAL(10,2) NULL,
  freight_value DECIMAL(10,2) NULL,
  PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
  order_id VARCHAR(32) NOT NULL,
  payment_sequential INT NOT NULL,
  payment_type VARCHAR(20) NULL,
  payment_installments INT NULL,
  payment_value DECIMAL(10,2) NULL,
  PRIMARY KEY (order_id, payment_sequential)
);

CREATE TABLE order_reviews (
  review_id VARCHAR(32) NOT NULL,
  order_id VARCHAR(32) NOT NULL,
  review_score TINYINT NULL,
  review_comment_title VARCHAR(MAX) NULL,
  review_comment_message VARCHAR(MAX) NULL,
  review_creation_date DATETIME2(0) NULL,
  review_answer_timestamp DATETIME2(0) NULL
);
GO

