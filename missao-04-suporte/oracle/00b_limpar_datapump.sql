-- Missao 04 (Oracle 26ai Free): remove as tabelas mestras de jobs antigos do Data Pump e os schemas de teste das tentativas de importacao
WHENEVER SQLERROR CONTINUE
CONNECT sys/"__PWD__"@//localhost:1521/FREEPDB1 AS SYSDBA
SET SERVEROUTPUT ON
BEGIN
  FOR j IN (SELECT owner_name, job_name FROM dba_datapump_jobs WHERE state IN ('NOT RUNNING', 'UNDEFINED')) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'DROP TABLE "' || j.owner_name || '"."' || j.job_name || '" PURGE';
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('nao foi possivel remover ' || j.job_name || ': ' || SQLERRM);
    END;
  END LOOP;
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('OLIST_T1', 'OLIST_T2', 'OLIST_T3', 'OLIST_T4', 'OLIST_TESTE')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
END;
/
SELECT COUNT(*) AS jobs_do_data_pump_restantes FROM dba_datapump_jobs;
EXIT
