# Relatório 03: o mesmo banco em quatro SGBDs e as diferenças de dialeto

**Ambiente:** PostgreSQL 16.16, MySQL 8.4.13, SQL Server 2022 (RTM-CU28, 16.0.4325.4, Developer) e Oracle AI Database 26ai Free (23.26.4.0.0), todos em Docker no Linux | **Base:** Olist (9 tabelas, cerca de 1,5 milhão de linhas) | **Data:** 30/11/2026

## Resumo

A mesma base foi carregada nos quatro bancos, e as consultas Q1 a Q7 da Missão 02 foram adaptadas a cada dialeto. As contagens das nove tabelas e os resultados das consultas são idênticos nos quatro. Nas avaliações (`order_reviews`), a fidelidade foi provada byte a byte: os totais de bytes são iguais nos quatro bancos, e o MD5 de cada uma das 40.977 mensagens tem 0 diferenças no SQL Server e no Oracle em relação ao PostgreSQL.

## Resultados (idênticos nos quatro bancos)

| Pergunta | Resultado |
|----------|-----------|
| Q1. Pedidos entregues | 96.478 de 99.441 |
| Q2. Receita dos pedidos entregues | R$ 15.422.461,77 em 96.477 pedidos |
| Q3. Ticket médio por pedido | R$ 159,86 |
| Q4. Meses com pedidos entregues | 22 (2016-10 a 2018-08), com pico em 2017-11 (7.289 pedidos) |
| Q5. Categoria líder em receita de itens | `health_beauty`, R$ 1.233.131,72 |
| Q6. Entregas atrasadas | 7.826 de 96.470 (8,11%) |
| Q7. Estado líder em receita | SP, com 37,41% |

## Verificações de fidelidade

| Verificação | PostgreSQL | MySQL | SQL Server | Oracle |
|-------------|------------|-------|------------|--------|
| Linhas das nove tabelas | referência | iguais | iguais | iguais |
| Consultas Q1 a Q7 | referência | iguais | iguais | iguais |
| Cidades com "ã" (38.796) e com "é" (7.430) na geolocalização | referência | não medido | iguais | iguais |
| Bytes de "são paulo" (24.918 linhas) | referência | iguais | iguais (após a correção) | não medido |
| Totais de `order_reviews`: 2.865.515 bytes nas mensagens, 141.272 nos títulos e soma das notas 405.471 | referência | iguais | iguais | iguais |
| MD5 de cada uma das 40.977 mensagens | referência | não medido | 0 diferenças | 0 diferenças |

## Diferenças de dialeto

| Tema | PostgreSQL | MySQL 8.4 | SQL Server 2022 | Oracle 26ai Free |
|------|------------|-----------|-----------------|------------------|
| Data e hora | `TIMESTAMP` | `DATETIME` | `DATETIME2(0)` | `TIMESTAMP(0)` |
| Texto e chave primária de texto | `TEXT` | `TEXT`; chave exige `VARCHAR(n)` | `VARCHAR(n)` em banco com collation UTF-8 | `VARCHAR2(n)` |
| Inteiro e decimal | `INTEGER`, `NUMERIC(10,2)` | `INT`, `DECIMAL(10,2)` | `INT`, `DECIMAL(10,2)` | `NUMBER(10)`, `NUMBER(10,2)` |
| Ponto flutuante | `DOUBLE PRECISION` | `DOUBLE` | `FLOAT` | `BINARY_DOUBLE` |
| Carga de CSV | `COPY` | `LOAD DATA LOCAL INFILE` com `NULLIF` | `BULK INSERT`; em `order_reviews`, arquivo intermediário | tabela externa (`ORACLE_LOADER`) e `INSERT ... SELECT` |
| Primeiras n linhas | `LIMIT` | `LIMIT` | `TOP` | `FETCH FIRST n ROWS ONLY` |
| Mês de uma data | `TO_CHAR(DATE_TRUNC('month', x), 'YYYY-MM')` | `DATE_FORMAT(x, '%Y-%m')` | `CONVERT(CHAR(7), x, 23)` | `TO_CHAR(x, 'YYYY-MM')` |
| Contagem condicional | `COUNT(*) FILTER (WHERE ...)` | `SUM(CASE WHEN ... THEN 1 ELSE 0 END)` | `SUM(CASE ...)` | `SUM(CASE ...)` |
| `GROUP BY 1` | aceita | aceita | não aceita | não aceita |
| Rótulo no resultado | `\echo` | `SELECT '...'` | `PRINT` | `PROMPT` |
| Comparação de texto (`LIKE`) | diferencia maiúsculas | não medido | a collation ignora maiúsculas e trata o "ã" decomposto como o "ã" normal (382 mensagens e 1 vendedor a mais na contagem de "ã") | compara por bytes e diferencia maiúsculas |
| UTF-8 | padrão | padrão (`utf8mb4`) | banco criado com collation UTF-8; `BULK INSERT` no Linux não aceita `CODEPAGE` e leu o UTF-8 como CP437, corrigido dentro do banco | padrão (`AL32UTF8`) |
| Armazenamento | volume do Docker | volume do Docker | volume do Docker | tablespace próprio (`OLIST_DATA`), porque a imagem leve não tem o `USERS` |

## Incidentes e lições aprendidas

**MySQL**

- O container caiu ao iniciar (`Exited (1)`) com `--secure-file-priv=/dados` e a pasta `dados` montada como somente leitura: a imagem tentou mudar o dono (`chown`) de `/dados` e falhou. Solução: `--local-infile=1` e carga com `LOAD DATA LOCAL INFILE`, em que o cliente lê o arquivo.

**SQL Server**

- O `BULK INSERT` no Linux não aceita `CODEPAGE` (Msg 16202) e leu o UTF-8 como CP437. Prova: ao reverter o texto como CP437, o banco deu 7.430 "é" e 249 "õ", exatamente os números do PostgreSQL (com CP850 deu 0). A correção roda dentro do banco, com uma tabela-trava para não ser aplicada duas vezes.
- O leitor de CSV falhou em `order_reviews` (Msg 7301), e o `Import-Csv` do PowerShell apagava espaços no início dos textos (9 mensagens e 2 títulos com um único espaço). Solução: arquivo intermediário gerado com `TextFieldParser`, sem apagar espaços.
- Linhas em branco consecutivas dentro dos comentários foram fundidas na carga (366 mensagens, 1.116 bytes). Solução: trocar as quebras de linha dentro das aspas por marcas `<CR>` e `<LF>` antes de qualquer leitor e devolvê-las depois da carga. Prova: MD5 de 40.977 mensagens com 0 diferenças.
- O arquivo de tradução de categorias tem quebra de linha CRLF e deixou o retorno de carro no fim de 70 nomes. Corrigido com `REPLACE`.
- Depois de religar o computador, o SQL Server aceitou conexões antes de terminar a recuperação dos bancos (Msg 5011), e o banco `olist` ficou sem registro, mas com os arquivos `olist.mdf` e `olist_log.ldf` no disco (Msg 5170 ao recriar). A causa não foi provada (hipótese: parada brusca do container). Solução: esperar todos os bancos ficarem ONLINE e remover arquivos órfãos antes de criar o banco.

**Oracle**

- A imagem leve não tem o tablespace `USERS` (ORA-00959). O script cria o `OLIST_DATA`.
- Em caso de erro, o SQL*Plus repete o comando na tela e expôs a senha de um `CREATE USER`. Correção: executar o comando dentro de um bloco PL/SQL. A senha exposta foi trocada com a recriação do volume do banco.
- A espera pela frase `DATABASE IS READY TO USE` no log não é confiável: o log guarda ocorrências antigas, e o script seguiu cedo demais (ORA-12541). Solução: testar a conexão com o listener até ele responder.

**PowerShell e Windows**

- A política de execução bloqueia arquivos `.ps1` (`PSSecurityException`). Solução: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File`.
- No PowerShell 5.1, aspas duplas dentro de argumentos de programas externos quebram. Solução: enviar o SQL por pipe e usar `sh -c '...'` com aspas simples.
- O texto vermelho `NativeCommandError` costuma ser só um aviso do programa (por exemplo, o aviso do MySQL sobre senha na linha de comando).

**Método**

- As hipóteses foram testadas com números antes de qualquer correção, e as que falharam foram registradas. A diferença de 382 mensagens com "ã" era a collation que ignora maiúsculas, mas o vendedor a mais permaneceu mesmo com collation sensível a maiúsculas (forma decomposta do "ã"). Os 9 comentários e 2 títulos a menos não eram "texto vazio entre aspas" (o PostgreSQL tinha 0), e sim espaços iniciais apagados pelo `Import-Csv`. A suspeita de CRLF convertido em LF estava errada (o SQL Server tinha retornos de carro), e a causa real eram linhas em branco fundidas.

## Limitações

- O MySQL não teve MD5 por mensagem nem contagem de "ã" na geolocalização. Foi conferido por contagens, totais de bytes de `order_reviews` e bytes de "são paulo". A sensibilidade a maiúsculas do MySQL não foi medida.
- O MySQL ainda não tem um script único de execução, como os do SQL Server e do Oracle.
- Desempenho e índices só foram comparados no PostgreSQL (Missão 02).
- Os quatro bancos rodam em containers Linux, em um laboratório local, com versões e edições gratuitas (SQL Server Developer, Oracle Free). Não representam um ambiente de produção.

## Como reproduzir

Com o `.env` preenchido (troque as senhas dos bancos novos; o SQL Server exige senha forte) e a pasta `dados` com os CSV:

- **MySQL:** `docker compose up -d mysql` e executar, na ordem, os scripts `01` a `04` de `missao-03-dialetos/mysql/` pelo cliente do MySQL dentro do container. Exemplo do `01`: `Get-Content missao-03-dialetos\mysql\01_criar_tabelas.sql -Raw | docker exec -i lab-mysql sh -c 'mysql -uroot -p$MYSQL_ROOT_PASSWORD --default-character-set=utf8mb4 olist'`. O `02` precisa também de `--local-infile=1`.
- **SQL Server:** `docker compose up -d sqlserver` e `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\missao-03-dialetos\sqlserver\executar_sqlserver.ps1`.
- **Oracle:** `docker compose up -d oracle` e `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\missao-03-dialetos\oracle\executar_oracle.ps1`.

Os scripts do SQL Server e do Oracle foram executados do zero, com os resultados guardados nas pastas `evidencias/` de cada banco.