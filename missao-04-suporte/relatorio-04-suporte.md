# Relatório 04: acesso, permissões, backup e restauração nos quatro bancos

**Ambiente:** PostgreSQL 16.16, MySQL 8.4.13, SQL Server 2022 (RTM-CU28) e Oracle AI Database 26ai Free (23.26.4.0.0), todos em Docker no Linux | **Base:** Olist (9 tabelas, cerca de 1,5 milhão de linhas) | **Data:** 09/12/2026

## Resumo

Em cada banco foram feitos um usuário somente leitura (`analista`), testes de escrita e de DDL negados, um backup, um incidente (dados apagados) e a restauração, conferida por contagens e totais. Nos quatro bancos o analista lê e não escreve, e as restaurações devolveram os dados idênticos. Dois achados mudaram o roteiro: no PostgreSQL, a restauração de uma tabela não recriou a chave estrangeira; no Oracle, o Data Pump não importa nesta imagem, e o backup foi trocado por um backup frio do volume.

## Acesso e permissões

| Tema | PostgreSQL | MySQL | SQL Server | Oracle |
|------|------------|-------|------------|--------|
| Como o usuário foi criado | `CREATE ROLE analista LOGIN` e `GRANT SELECT ON ALL TABLES` | `CREATE USER` e `GRANT SELECT ON olist.*` | `CREATE LOGIN`, `CREATE USER` e `ALTER ROLE db_datareader ADD MEMBER` | papel `olist_leitura` com `SELECT` em cada tabela, `CREATE USER` e `GRANT CREATE SESSION` |
| Leitura | funciona (99.441 pedidos, inclusive as views) | funciona | funciona | funciona |
| INSERT, UPDATE e DELETE negados | `permission denied for table` | `ERROR 1142` (command denied) | `Msg 229` | `ORA-41900: missing ... privilege` |
| DROP TABLE negado | `must be owner of table` | `ERROR 1142` | `Msg 3701` | `ORA-01031` |
| CREATE TABLE negado | `permission denied for schema public` | `ERROR 1142` | `Msg 262` | `ORA-01031` |
| Contagem depois dos testes | 99.441 | 99.441 | 99.441 | 99.441 |

## Backup, incidente e restauração

| Banco | Ferramenta | Backup | Incidente | Restauração | Conferência |
|-------|------------|--------|-----------|-------------|-------------|
| PostgreSQL | `pg_dump -Fc` | 4,55 s; 43,9 MB | `DROP TABLE order_reviews` | `pg_restore -t`: 0,36 s | 99.224 linhas, 2.865.515 bytes, soma das notas 405.471; chaves estrangeiras 5 e depois 6 |
| MySQL | `mysqldump --single-transaction` | 3,2 s; 137 MB | `DROP DATABASE olist` | 19,95 s | nove contagens, totais de `order_reviews` e 6 chaves estrangeiras idênticos |
| SQL Server | `BACKUP DATABASE` com `COMPRESSION` e `CHECKSUM`, mais `RESTORE VERIFYONLY` | 0,78 s (backup e verificação); 50,4 MB | `DROP DATABASE olist` | `RESTORE`: 1,67 s (4,55 s medidos no script) | nove contagens, totais e 6 chaves estrangeiras idênticos |
| Oracle | backup frio do volume Docker (`tar` compactado) | 143,6 s (parada e compactação); 1,04 GB | `DROP USER olist CASCADE` | 55,33 s (inclui o reinício) | nove contagens, acentos e totais de `order_reviews` idênticos |

Os números não são comparáveis entre si: o PostgreSQL restaurou uma tabela, o MySQL e o SQL Server restauraram o banco inteiro, e o Oracle restaurou o volume da instância inteira, com parada e reinício do container.

## Achados

### PostgreSQL: a restauração de uma tabela não recria a chave estrangeira

Depois de `DROP TABLE order_reviews`, o `pg_restore -t order_reviews` devolveu os dados (99.224 linhas, 2.865.515 bytes e soma das notas 405.471) e as permissões do analista, mas a chave `fk_reviews_orders` não voltou: o banco tinha 5 chaves estrangeiras logo depois da restauração e 6 depois de recriá-la com `ALTER TABLE`. Lição: depois de restaurar uma tabela, conferir as restrições.

### Oracle: o Data Pump não restaura nesta imagem

- A exportação em modo SCHEMA falha com `ORA-00600: [unable to load XDB library]`: o job terminou como `STOPPED` e gerou um arquivo de 45 KB.
- Em modo TABLE a exportação funciona (98.455.552 bytes), mas a importação falhou nas quatro variantes testadas (modo TABLE com e sem filtros e modo SCHEMA) com `ORA-31694` e `ORA-65047` (`SYS.ALL_XML_TABLES` inválido). Minha hipótese, não confirmada, é que a imagem leve venha sem os componentes de XML DB.
- Solução adotada: backup frio do volume Docker (parar o container, compactar o volume e devolvê-lo).
- Na primeira execução, o script apagou o schema sem verificar que o backup tinha terminado (job `STOPPED`). Em outra execução, que não foi observada, o schema também ficou vazio depois de uma restauração que falhou, e a limpeza do script apagou o backup e o log antes de eu conferi-los. Nenhum dado se perdeu: o schema foi reconstruído a partir dos CSV com o script da Missão 03. Depois disso o script passou a ter uma trava de validação.

## Lições aprendidas

- Um backup só vale depois de restaurado: testar a restauração antes de apagar qualquer dado.
- A trava de segurança deve olhar o resultado desta execução (estado do job, tamanho do arquivo, parada limpa), e não um log que pode ser de uma execução antiga.
- Nunca apagar o backup anterior antes de validar o novo; usar nomes com data e guardar os arquivos fora do container.
- Arquivos copiados para o container com `docker cp` ficam com dono `root` e podem impedir o Oracle de sobrescrevê-los.
- Depois de ligar o computador, o motor do Docker e o banco demoram a ficar prontos: os scripts esperam o motor e o listener em vez de assumir.
- SQL Server: `BACKUP` com `CHECKSUM` e `RESTORE VERIFYONLY` validam o arquivo antes do incidente, e o login (que vive no `master`) se religa ao usuário restaurado.
- Oracle: o schema é o banco da aplicação, e o incidente foi `DROP USER ... CASCADE`. Um backup frio exige parar o banco e devolve a instância inteira ao instante do backup.

## Limitações

- Na Missão 04, o papel `analista` do PostgreSQL não tem senha e o teste usa o socket local do container; a Missão 05 define uma senha para ele (guardada no `.env`) para o Metabase conectar pela rede. Em ambiente real, restringir também o `pg_hba.conf`.
- Os backups do PostgreSQL, do MySQL e do SQL Server são lógicos ou de um banco só, e o do Oracle é físico e de instância. Os tempos foram medidos em laboratório local, em uma execução, e não representam produção.
- Backup agendado não foi implementado: todos os backups foram manuais, por script.
- O backup do Oracle tem 1,04 GB e exige parar o banco.
- Não foi testada a restauração de uma única tabela no MySQL e no SQL Server, nem políticas de senha e auditoria.
- A pasta `backups/` fica fora do Git.

## Como reproduzir

Com os quatro bancos carregados (Missão 03) e o `.env` preenchido, execute para cada banco: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\missao-04-suporte\<banco>\executar_<banco>.ps1`, com `<banco>` igual a `postgresql`, `mysql`, `sqlserver` ou `oracle`. Cada script cria o usuário `analista` com senha aleatória (não é mostrada nem gravada), faz o backup, o incidente e a restauração, e confere os resultados. O Oracle precisa de cerca de 1 GB livre em `backups/`. As saídas estão nas pastas `evidencias/`.