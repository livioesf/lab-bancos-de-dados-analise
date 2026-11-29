-- Missao 03 (SQL Server 2022): restaura CR+LF nas quebras de linha das mensagens
-- Causa: o leitor de CSV do .NET (TextFieldParser) converteu CR+LF em LF dentro dos campos entre aspas.
-- So e aplicado depois de confirmar que no PostgreSQL todas as quebras sao CR+LF.
SET NOCOUNT ON;
UPDATE order_reviews SET review_comment_message = REPLACE(review_comment_message, CHAR(10), CHAR(13) + CHAR(10)) WHERE review_comment_message LIKE '%' + CHAR(10) + '%';
GO
