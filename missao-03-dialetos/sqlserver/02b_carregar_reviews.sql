-- Missao 03 (SQL Server 2022): carga de order_reviews por arquivo intermediario
-- O leitor de CSV do SQL Server falhou neste arquivo (erro 7301): ele tem quebras de linha dentro das aspas.
-- Solucao: o PowerShell le o CSV e grava um arquivo com delimitadores raros (<|> entre campos e <#> no fim da linha), que o BULK INSERT padrao le.
TRUNCATE TABLE order_reviews;
GO
BULK INSERT order_reviews FROM '/dados/reviews_intermediario.tmp' WITH (FIELDTERMINATOR = '<|>', ROWTERMINATOR = '<#>', KEEPNULLS, CHECK_CONSTRAINTS, TABLOCK);
GO
SELECT COUNT(*) AS linhas_order_reviews FROM order_reviews;
GO
