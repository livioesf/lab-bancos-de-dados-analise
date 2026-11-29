-- Missao 03 (SQL Server 2022): remove o retorno de carro que o BULK INSERT deixou no fim do nome em ingles
-- Causa: o arquivo de traducao usa quebra de linha CRLF e o terminador usado na carga era LF; o CR ficou na ultima coluna.
SET NOCOUNT ON;
SELECT COUNT(*) AS traducao_com_cr_antes FROM product_category_translation WHERE product_category_name_english LIKE '%' + CHAR(13) + '%';
GO
UPDATE product_category_translation SET product_category_name_english = REPLACE(REPLACE(product_category_name_english, CHAR(13), ''), CHAR(10), '');
GO
SELECT COUNT(*) AS traducao_com_cr_depois FROM product_category_translation WHERE product_category_name_english LIKE '%' + CHAR(13) + '%';
GO
