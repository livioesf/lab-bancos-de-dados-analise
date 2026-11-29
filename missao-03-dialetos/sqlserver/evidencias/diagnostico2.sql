SET NOCOUNT ON;
PRINT '--- A2. contagens apos reverter como CP437 e como CP850 ---';
SELECT
  SUM(CASE WHEN a.r437 LIKE '%' + NCHAR(233) + '%' THEN 1 ELSE 0 END) AS e_agudo_437,
  SUM(CASE WHEN a.r850 LIKE '%' + NCHAR(233) + '%' THEN 1 ELSE 0 END) AS e_agudo_850,
  SUM(CASE WHEN a.r437 LIKE '%' + NCHAR(245) + '%' THEN 1 ELSE 0 END) AS o_til_437,
  SUM(CASE WHEN a.r850 LIKE '%' + NCHAR(245) + '%' THEN 1 ELSE 0 END) AS o_til_850,
  SUM(CASE WHEN a.r437 LIKE '%?%' THEN 1 ELSE 0 END) AS interrog_437,
  SUM(CASE WHEN a.r850 LIKE '%?%' THEN 1 ELSE 0 END) AS interrog_850
FROM geolocation g
CROSS APPLY (SELECT
  CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(g.geolocation_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP437_CI_AS))) AS r437,
  CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(g.geolocation_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP850_CI_AS))) AS r850) a;
GO
PRINT '--- B2. order_reviews com colunas de texto sem MAX (1000 linhas) ---';
IF OBJECT_ID('rev_teste') IS NOT NULL DROP TABLE rev_teste;
GO
CREATE TABLE rev_teste (review_id VARCHAR(32) NOT NULL, order_id VARCHAR(32) NOT NULL, review_score TINYINT NULL, review_comment_title VARCHAR(500) NULL, review_comment_message VARCHAR(4000) NULL, review_creation_date DATETIME2(0) NULL, review_answer_timestamp DATETIME2(0) NULL);
GO
BULK INSERT rev_teste FROM '/dados/olist_order_reviews_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, LASTROW = 1001);
GO
SELECT COUNT(*) AS linhas_b2 FROM rev_teste;
GO
DROP TABLE rev_teste;
GO
