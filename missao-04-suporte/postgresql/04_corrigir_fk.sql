-- Missao 04 (PostgreSQL 16): recria a chave estrangeira que o pg_restore -t nao restaurou
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_reviews_orders') THEN
    ALTER TABLE order_reviews ADD CONSTRAINT fk_reviews_orders FOREIGN KEY (order_id) REFERENCES orders (order_id);
  END IF;
END
$do$;
SELECT COUNT(*) AS chaves_estrangeiras FROM pg_constraint WHERE contype = 'f';
