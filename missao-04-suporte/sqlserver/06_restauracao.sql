-- Missao 04 (SQL Server 2022): restauracao do banco olist a partir do backup guardado no computador
USE master;
RESTORE DATABASE olist FROM DISK = '/var/opt/mssql/backup/olist_restore.bak' WITH REPLACE, CHECKSUM;
GO
SELECT name, state_desc FROM sys.databases WHERE name = 'olist';
GO
