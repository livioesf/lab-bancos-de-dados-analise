-- Missao 04 (Oracle 26ai Free): incidente - o schema olist e apagado (no Oracle, o schema e o banco da aplicacao)
WHENEVER SQLERROR EXIT FAILURE
CONNECT sys/"__PWD__"@//localhost:1521/FREEPDB1 AS SYSDBA
DROP USER olist CASCADE;
SELECT COUNT(*) AS olist_existe FROM dba_users WHERE username = 'OLIST';
EXIT
