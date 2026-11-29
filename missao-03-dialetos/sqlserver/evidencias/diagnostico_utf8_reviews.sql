SET NOCOUNT ON;
PRINT '--- A. cidades com til apos reverter a leitura como CP437 e como CP850 (o PostgreSQL tem 38796) ---';
SELECT
  SUM(CASE WHEN CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(geolocation_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP437_CI_AS))) LIKE '%' + NCHAR(227) + '%' THEN 1 ELSE 0 END) AS til_cp437,
  SUM(CASE WHEN CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(geolocation_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP850_CI_AS))) LIKE '%' + NCHAR(227) + '%' THEN 1 ELSE 0 END) AS til_cp850
FROM geolocation;
GO
PRINT '--- B. testes de carga do order_reviews em tabela de teste ---';
IF OBJECT_ID('rev_teste') IS NOT NULL DROP TABLE rev_teste;
CREATE TABLE rev_teste (review_id VARCHAR(32) NOT NULL, order_id VARCHAR(32) NOT NULL, review_score TINYINT NULL, review_comment_title VARCHAR(MAX) NULL, review_comment_message VARCHAR(MAX) NULL, review_creation_date DATETIME2(0) NULL, review_answer_timestamp DATETIME2(0) NULL);
GO
PRINT 'V1: padrao do FORMAT CSV';
BULK INSERT rev_teste FROM '/dados/olist_order_reviews_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2);
GO
SELECT COUNT(*) AS linhas_v1 FROM rev_teste;
GO
TRUNCATE TABLE rev_teste;
GO
PRINT 'V2: com FIELDTERMINATOR e ROWTERMINATOR 0x0a, sem KEEPNULLS e sem TABLOCK';
BULK INSERT rev_teste FROM '/dados/olist_order_reviews_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a');
GO
SELECT COUNT(*) AS linhas_v2 FROM rev_teste;
GO
TRUNCATE TABLE rev_teste;
GO
PRINT 'V3: so as 1000 primeiras linhas';
BULK INSERT rev_teste FROM '/dados/olist_order_reviews_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, LASTROW = 1001);
GO
SELECT COUNT(*) AS linhas_v3 FROM rev_teste;
GO
DROP TABLE rev_teste;
GO
