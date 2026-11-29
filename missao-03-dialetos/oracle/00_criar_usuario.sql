-- Missao 03 (Oracle AI Database 26ai Free): tablespace, usuario olist e diretorio de leitura dos CSV
-- Entra por autenticacao do sistema operacional (dentro do container, sem senha), para nao depender da senha do SYS.
-- Redefine as senhas de SYS e SYSTEM para a senha atual do container (ORACLE_PWD).
-- A imagem leve nao tem o tablespace USERS (ORA-00959): cria olist_data na pasta dos arquivos de dados do banco.
-- Os comandos com senha rodam dentro de PL/SQL, para a senha nao ser repetida na tela em caso de erro.
-- Recria o usuario olist do zero (DROP USER ... CASCADE, se existir). Nao afeta os outros bancos.
WHENEVER SQLERROR EXIT FAILURE
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
CONNECT / AS SYSDBA
BEGIN
  EXECUTE IMMEDIATE 'ALTER USER sys IDENTIFIED BY "__PWD__" CONTAINER=ALL';
  EXECUTE IMMEDIATE 'ALTER USER system IDENTIFIED BY "__PWD__" CONTAINER=ALL';
  DBMS_OUTPUT.PUT_LINE('senhas de SYS e SYSTEM redefinidas');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('nao foi possivel redefinir as senhas de SYS e SYSTEM: ' || SQLERRM);
END;
/
ALTER SESSION SET CONTAINER = FREEPDB1;
DECLARE
  n NUMBER;
  dir VARCHAR2(512);
  ts VARCHAR2(30) := 'OLIST_DATA';
BEGIN
  SELECT COUNT(*) INTO n FROM dba_users WHERE username = 'OLIST';
  IF n > 0 THEN
    EXECUTE IMMEDIATE 'DROP USER olist CASCADE';
  END IF;
  SELECT COUNT(*) INTO n FROM dba_tablespaces WHERE tablespace_name = ts;
  IF n = 0 THEN
    SELECT SUBSTR(file_name, 1, INSTR(file_name, '/', -1)) INTO dir FROM dba_data_files WHERE ROWNUM = 1;
    EXECUTE IMMEDIATE 'CREATE TABLESPACE ' || ts || ' DATAFILE ''' || dir || 'olist_data01.dbf'' SIZE 300M AUTOEXTEND ON NEXT 100M MAXSIZE 4G';
  END IF;
  EXECUTE IMMEDIATE 'CREATE USER olist IDENTIFIED BY "__PWD__" DEFAULT TABLESPACE ' || ts || ' QUOTA UNLIMITED ON ' || ts;
END;
/
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW TO olist;
CREATE OR REPLACE DIRECTORY dados_dir AS '/dados';
GRANT READ ON DIRECTORY dados_dir TO olist;
SELECT tablespace_name, status FROM dba_tablespaces ORDER BY 1;
SELECT username, default_tablespace FROM dba_users WHERE username = 'OLIST';
EXIT
