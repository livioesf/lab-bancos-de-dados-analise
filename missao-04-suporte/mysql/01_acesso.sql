-- Missao 04 (MySQL 8.4): usuario somente leitura para analistas (a senha aleatoria entra no lugar de __PWD__ dentro do container)
DROP USER IF EXISTS 'analista'@'%';
CREATE USER 'analista'@'%' IDENTIFIED BY '__PWD__';
GRANT SELECT ON olist.* TO 'analista'@'%';
SELECT '=== permissoes do analista ===' AS info;
SHOW GRANTS FOR 'analista'@'%';
