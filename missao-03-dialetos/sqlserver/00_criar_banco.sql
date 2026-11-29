-- Missao 03 (SQL Server 2022): recria o banco olist com collation UTF-8
-- Motivo: BULK INSERT no Linux nao aceita CODEPAGE; com collation UTF-8 o VARCHAR guarda os bytes UTF-8 do CSV sem conversao.
IF DB_ID('olist') IS NOT NULL
BEGIN
  ALTER DATABASE olist SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
  DROP DATABASE olist;
END
GO
CREATE DATABASE olist COLLATE Latin1_General_100_CI_AS_SC_UTF8;
GO
