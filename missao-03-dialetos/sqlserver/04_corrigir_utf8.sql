-- Missao 03 (SQL Server 2022): corrige o texto lido pelo BULK INSERT
-- Causa: no Linux o BULK INSERT nao aceita CODEPAGE e le o arquivo como CP437 (pagina OEM padrao); cada byte UTF-8 virou um caractere.
-- Correcao: volta para os bytes originais (CP437) e reinterpreta como UTF-8 (banco com collation UTF-8).
-- Cada tabela e corrigida uma unica vez: a tabela _fix_utf8 funciona como trava (rodar duas vezes estragaria os acentos).
IF OBJECT_ID('dbo._fix_utf8') IS NULL CREATE TABLE dbo._fix_utf8 (tabela VARCHAR(50) NOT NULL PRIMARY KEY);
GO
IF NOT EXISTS (SELECT 1 FROM dbo._fix_utf8 WHERE tabela = 'customers')
BEGIN
  UPDATE customers SET customer_city = CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(customer_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP437_CI_AS)));
  INSERT INTO dbo._fix_utf8 VALUES ('customers');
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo._fix_utf8 WHERE tabela = 'sellers')
BEGIN
  UPDATE sellers SET seller_city = CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(seller_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP437_CI_AS)));
  INSERT INTO dbo._fix_utf8 VALUES ('sellers');
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo._fix_utf8 WHERE tabela = 'geolocation')
BEGIN
  UPDATE geolocation SET geolocation_city = CONVERT(VARCHAR(200), CONVERT(VARBINARY(400), CONVERT(VARCHAR(200), CAST(geolocation_city AS NVARCHAR(200)) COLLATE SQL_Latin1_General_CP437_CI_AS)));
  INSERT INTO dbo._fix_utf8 VALUES ('geolocation');
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo._fix_utf8 WHERE tabela = 'order_reviews') AND (SELECT COUNT(*) FROM order_reviews) > 0
BEGIN
  UPDATE order_reviews SET
    review_comment_title = CONVERT(VARCHAR(MAX), CONVERT(VARBINARY(MAX), CONVERT(VARCHAR(MAX), CAST(review_comment_title AS NVARCHAR(MAX)) COLLATE SQL_Latin1_General_CP437_CI_AS))),
    review_comment_message = CONVERT(VARCHAR(MAX), CONVERT(VARBINARY(MAX), CONVERT(VARCHAR(MAX), CAST(review_comment_message AS NVARCHAR(MAX)) COLLATE SQL_Latin1_General_CP437_CI_AS)));
  INSERT INTO dbo._fix_utf8 VALUES ('order_reviews');
END
GO
