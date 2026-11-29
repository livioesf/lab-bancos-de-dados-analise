-- Missao 03 (Oracle AI Database 26ai Free): teste da carga por tabela externa, com a tabela sellers
-- A tabela externa le o CSV direto de /dados (diretorio dados_dir); NOTRIM preserva espacos; RTRIM remove o retorno de carro (CRLF).
WHENEVER SQLERROR EXIT FAILURE
CONNECT olist/"__PWD__"@//localhost:1521/FREEPDB1
SET LINESIZE 200
SET PAGESIZE 100
SELECT parameter, value FROM nls_database_parameters WHERE parameter IN ('NLS_CHARACTERSET', 'NLS_NCHAR_CHARACTERSET');
CREATE TABLE ext_sellers (
  seller_id VARCHAR2(32),
  seller_zip_code_prefix VARCHAR2(5),
  seller_city VARCHAR2(200),
  seller_state VARCHAR2(10)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY dados_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE NOBADFILE NODISCARDFILE NOLOGFILE SKIP 1
    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' NOTRIM MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('olist_sellers_dataset.csv')
)
REJECT LIMIT 0;
SELECT COUNT(*) AS linhas_externas FROM ext_sellers;
INSERT INTO sellers SELECT seller_id, seller_zip_code_prefix, seller_city, RTRIM(seller_state, CHR(13)) FROM ext_sellers;
COMMIT;
SELECT COUNT(*) AS linhas_sellers FROM sellers;
SELECT COUNT(*) AS vendedores_com_a_til FROM sellers WHERE seller_city LIKE '%' || UNISTR('\00E3') || '%';
SELECT seller_id, UTL_RAW.CAST_TO_RAW(seller_city) AS bytes_hex FROM sellers WHERE REGEXP_LIKE(seller_city, '[^ -~]');
EXIT
