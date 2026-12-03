-- Missao 04 (SQL Server 2022): backup completo com CHECKSUM e verificacao do arquivo
BACKUP DATABASE olist TO DISK = '/var/opt/mssql/backup/olist_m4.bak' WITH FORMAT, INIT, COMPRESSION, CHECKSUM;
GO
RESTORE VERIFYONLY FROM DISK = '/var/opt/mssql/backup/olist_m4.bak' WITH CHECKSUM;
GO
