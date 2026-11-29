-- Missao 03 (SQL Server 2022): libera a trava de correcao de acentos so para order_reviews (a tabela sera recarregada)
DELETE FROM dbo._fix_utf8 WHERE tabela = 'order_reviews';
GO
