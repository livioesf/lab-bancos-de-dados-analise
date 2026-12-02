-- Missao 04 (PostgreSQL 16): usuario somente leitura para analistas
-- O papel nao tem senha: no laboratorio o teste usa o socket local do container. Em ambiente real, defina senha e ajuste o pg_hba.conf.
DO $do$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'analista') THEN
    CREATE ROLE analista LOGIN;
  END IF;
END
$do$;
GRANT CONNECT ON DATABASE olist TO analista;
GRANT USAGE ON SCHEMA public TO analista;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO analista;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO analista;
\echo '=== papel analista ==='
\du analista
\echo '=== privilegios da tabela orders ==='
\dp orders
