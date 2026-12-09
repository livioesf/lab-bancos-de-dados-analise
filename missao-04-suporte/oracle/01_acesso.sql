-- Missao 04 (Oracle 26ai Free): papel olist_leitura e usuario analista somente leitura (a senha aleatoria entra no lugar de __APWD__ dentro do container)
WHENEVER SQLERROR EXIT FAILURE
CONNECT sys/"__PWD__"@//localhost:1521/FREEPDB1 AS SYSDBA
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON
DECLARE
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM dba_users WHERE username = 'ANALISTA';
  IF n > 0 THEN
    EXECUTE IMMEDIATE 'DROP USER analista CASCADE';
  END IF;
  SELECT COUNT(*) INTO n FROM dba_roles WHERE role = 'OLIST_LEITURA';
  IF n > 0 THEN
    EXECUTE IMMEDIATE 'DROP ROLE olist_leitura';
  END IF;
  EXECUTE IMMEDIATE 'CREATE ROLE olist_leitura';
  FOR t IN (SELECT table_name FROM dba_tables WHERE owner = 'OLIST') LOOP
    EXECUTE IMMEDIATE 'GRANT SELECT ON olist.' || t.table_name || ' TO olist_leitura';
  END LOOP;
  EXECUTE IMMEDIATE 'CREATE USER analista IDENTIFIED BY "__APWD__" DEFAULT TABLESPACE olist_data QUOTA 0 ON olist_data';
  EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO analista';
  EXECUTE IMMEDIATE 'GRANT olist_leitura TO analista';
  DBMS_OUTPUT.PUT_LINE('usuario analista criado com o papel olist_leitura');
END;
/
SELECT grantee, privilege FROM dba_sys_privs WHERE grantee = 'ANALISTA';
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'ANALISTA';
SELECT COUNT(*) AS tabelas_com_select_no_papel FROM dba_tab_privs WHERE grantee = 'OLIST_LEITURA' AND privilege = 'SELECT';
EXIT
