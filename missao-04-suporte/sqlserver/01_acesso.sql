-- Missao 04 (SQL Server 2022): login e usuario somente leitura para analistas (a senha aleatoria entra no lugar de __PWD__ dentro do container)
SET NOCOUNT ON;
USE olist;
IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'analista') DROP USER analista;
GO
USE master;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'analista') DROP LOGIN analista;
GO
CREATE LOGIN analista WITH PASSWORD = '__PWD__', CHECK_POLICY = ON, DEFAULT_DATABASE = olist;
GO
USE olist;
CREATE USER analista FOR LOGIN analista;
ALTER ROLE db_datareader ADD MEMBER analista;
GO
PRINT '=== papeis do analista no banco olist ===';
SELECT r.name AS papel FROM sys.database_role_members m JOIN sys.database_principals r ON r.principal_id = m.role_principal_id JOIN sys.database_principals u ON u.principal_id = m.member_principal_id WHERE u.name = 'analista';
GO
