-- Missao 04 (PostgreSQL 16): conta as chaves estrangeiras do banco (esperado: 6)
SELECT COUNT(*) AS chaves_estrangeiras FROM pg_constraint WHERE contype = 'f';
