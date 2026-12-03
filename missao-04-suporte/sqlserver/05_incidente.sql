-- Missao 04 (SQL Server 2022): incidente - o banco olist e apagado
USE master;
ALTER DATABASE olist SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE olist;
GO
SELECT CASE WHEN DB_ID('olist') IS NULL THEN 'olist nao existe mais' ELSE 'olist ainda existe' END AS estado;
GO
