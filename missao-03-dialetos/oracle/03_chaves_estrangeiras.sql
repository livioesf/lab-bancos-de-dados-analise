-- Missao 03 (Oracle AI Database 26ai Free): chaves estrangeiras (relacoes entre as tabelas)
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
ALTER TABLE orders ADD CONSTRAINT fk_orders_customers FOREIGN KEY (customer_id) REFERENCES customers (customer_id);
ALTER TABLE order_items ADD CONSTRAINT fk_items_orders FOREIGN KEY (order_id) REFERENCES orders (order_id);
ALTER TABLE order_items ADD CONSTRAINT fk_items_products FOREIGN KEY (product_id) REFERENCES products (product_id);
ALTER TABLE order_items ADD CONSTRAINT fk_items_sellers FOREIGN KEY (seller_id) REFERENCES sellers (seller_id);
ALTER TABLE order_payments ADD CONSTRAINT fk_payments_orders FOREIGN KEY (order_id) REFERENCES orders (order_id);
ALTER TABLE order_reviews ADD CONSTRAINT fk_reviews_orders FOREIGN KEY (order_id) REFERENCES orders (order_id);
EXIT
