# Laboratório de Bancos de Dados para Análise de Dados

PostgreSQL, MySQL, SQL Server e Oracle: carga de dados, consultas analíticas, desempenho, runbooks de suporte e um dashboard de vendas.

![Dashboard de vendas no Metabase](missao-05-dashboard/img/01-visao-geral.png)

## Objetivo

Praticar SQL e rotinas de suporte em quatro bancos relacionais, usando a mesma base de dados em todos. Cada exercício de suporte é tratado como um incidente: o que aconteceu, como foi diagnosticado, como foi recuperado e quanto tempo levou.

## Resultados

| Tema | Resultado |
|------|-----------|
| Carga | A mesma base (9 tabelas, cerca de 1,5 milhão de linhas) carregada nos quatro bancos, com as contagens idênticas; as 40.977 mensagens de avaliação, com acentos, conferidas por MD5 no SQL Server e no Oracle, sem nenhuma diferença |
| Análise | Receita de R$ 15.422.461,77 em 96.477 pedidos entregues, ticket médio de R$ 159,86 e 8,11% das entregas atrasadas |
| Desempenho | Um índice em `geolocation` reduziu uma consulta de 31,428 ms para 0,104 ms (cerca de 300 vezes) |
| Suporte | Usuário somente leitura, backup, incidente e restauração nos quatro bancos, com os dados idênticos depois de restaurar |
| Achados | O `pg_restore -t` não recria a chave estrangeira da tabela restaurada; o Data Pump do Oracle (imagem leve) exporta mas não importa, e o backup foi trocado por um backup frio do volume |
| Dashboard | 9 cartões no Metabase, criados por script, com os números conferidos nos quatro bancos |

## Base de dados

A base usada é o *Brazilian E-Commerce Public Dataset by Olist*, publicada no Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce. Ela reúne cerca de 100 mil pedidos de 2016 a 2018, em nove tabelas relacionadas: clientes, geolocalização, pedidos, itens do pedido, pagamentos, avaliações, produtos, vendedores e tradução de categorias.

Os arquivos não estão neste repositório. Para reproduzir o laboratório, baixe o zip na página acima e extraia os CSVs na pasta `dados/`, na raiz do projeto. Créditos à Olist pela disponibilização dos dados. Licença do dataset: CC BY-NC-SA 4.0 (atribuição, uso não comercial e compartilhamento pela mesma licença), conforme a página do Kaggle; os arquivos não são redistribuídos neste repositório.

## Modelo de dados

O diagrama mostra as chaves e as relações declaradas no banco. As colunas completas estão em `missao-01-postgresql/01_criar_tabelas.sql`. As tabelas `geolocation` e `product_category_translation` não têm chave estrangeira; a ligação da tradução com `products` é só lógica (pelo nome da categoria).

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "faz"
    ORDERS ||--o{ ORDER_ITEMS : "contém"
    PRODUCTS ||--o{ ORDER_ITEMS : "aparece em"
    SELLERS ||--o{ ORDER_ITEMS : "vende"
    ORDERS ||--o{ ORDER_PAYMENTS : "é pago por"
    ORDERS ||--o{ ORDER_REVIEWS : "recebe"
    PRODUCT_CATEGORY_TRANSLATION ||..o{ PRODUCTS : "traduz (sem FK)"

    CUSTOMERS {
        varchar customer_id PK
        varchar customer_unique_id
    }
    ORDERS {
        varchar order_id PK
        varchar customer_id FK
        varchar order_status
    }
    ORDER_ITEMS {
        varchar order_id PK, FK
        int order_item_id PK
        varchar product_id FK
        varchar seller_id FK
    }
    ORDER_PAYMENTS {
        varchar order_id PK, FK
        int payment_sequential PK
    }
    ORDER_REVIEWS {
        varchar review_id
        varchar order_id FK
    }
    PRODUCTS {
        varchar product_id PK
        text product_category_name
    }
    SELLERS {
        varchar seller_id PK
    }
    PRODUCT_CATEGORY_TRANSLATION {
        text product_category_name PK
        text product_category_name_english
    }
    GEOLOCATION {
        varchar geolocation_zip_code_prefix
    }
```

## Estrutura do repositório

```text
dados/                  CSVs da Olist (não versionada)
backups/                backups gerados pelos scripts (não versionada)
docs/                   teste de reprodução em um clone novo
missao-01-postgresql/   modelagem, carga, backup e restore (runbook)
missao-02-postgresql/   consultas analíticas, views, plano de execução e índice
missao-03-dialetos/     MySQL, SQL Server e Oracle: carga, consultas e diferenças entre dialetos
missao-04-suporte/      acesso, permissões, backup, incidente e restauração nos quatro bancos
missao-05-dashboard/    Metabase: consultas, scripts e relatório
docker-compose.yml      bancos e Metabase, por perfis
.env.example            modelo do arquivo .env (as senhas reais ficam no .env, fora do Git)
```

## Como reproduzir

Testado em um clone novo do repositório, no Windows com Docker Desktop (WSL 2) e PowerShell 5.1: Missão 01 (passos 1 a 6 abaixo), Missão 02, a parte PostgreSQL da Missão 04 e a Missão 05; o resultado está em `docs/teste-de-reproducao.md`. As Missões 03 e 04 nos demais bancos foram executadas pelos scripts do repositório, com as saídas em `evidencias/`. Pré-requisitos: Docker Desktop e Git.

1. Clone o repositório e entre na pasta:

```powershell
git clone https://github.com/livioesf/lab-bancos-de-dados-analise.git
cd lab-bancos-de-dados-analise
```

2. Baixe a base (link na seção "Base de dados"), crie a pasta `dados` na raiz do projeto e extraia os CSVs nela.

3. Crie o arquivo `.env` a partir do exemplo e troque todas as senhas `troque_esta_senha` por senhas próprias (o SQL Server exige senha forte):

```powershell
Copy-Item .env.example .env
notepad .env
```

4. Suba o banco:

```powershell
docker compose up -d
```

5. Crie as tabelas, carregue os dados e crie as relações:

```powershell
Get-Content missao-01-postgresql\01_criar_tabelas.sql -Raw | docker exec -i lab-postgres psql -U lab_admin -d olist -v ON_ERROR_STOP=1
Get-Content missao-01-postgresql\02_carregar_dados.sql -Raw | docker exec -i lab-postgres psql -U lab_admin -d olist -v ON_ERROR_STOP=1
Get-Content missao-01-postgresql\03_chaves_estrangeiras.sql -Raw | docker exec -i lab-postgres psql -U lab_admin -d olist -v ON_ERROR_STOP=1
```

6. Confira a carga. O resultado deve ser igual ao de `missao-01-postgresql/evidencias/contagem_antes.txt`:

```powershell
Get-Content missao-01-postgresql\contagem.sql -Raw | docker exec -i lab-postgres psql -U lab_admin -d olist
```

7. Para consultar o banco, abra uma sessão interativa:

```powershell
docker exec -it lab-postgres psql -U lab_admin -d olist
```

Para reproduzir a Missão 02, execute na ordem os cinco scripts de `missao-02-postgresql/` (`01` a `05`), do mesmo modo que os scripts da Missão 01. Um exemplo de comando está no relatório da missão.

Para reproduzir a Missão 03, siga a seção "Como reproduzir" do relatório da missão (`missao-03-dialetos/relatorio-03-dialetos.md`): o MySQL usa os scripts numerados de `missao-03-dialetos/mysql/`, e o SQL Server e o Oracle têm um script que executa o fluxo completo (`executar_sqlserver.ps1` e `executar_oracle.ps1`). No `.env`, troque as senhas dos bancos novos; o SQL Server exige senha forte.

Para reproduzir a Missão 04, com os bancos da Missão 03 carregados, execute o script `executar_<banco>.ps1` de cada pasta de `missao-04-suporte/` (`postgresql`, `mysql`, `sqlserver` e `oracle`), como descrito no relatório da missão (`missao-04-suporte/relatorio-04-suporte.md`). O backup do Oracle é um backup frio do volume e precisa de cerca de 1 GB livre em `backups/`.

Para reproduzir a Missão 05, com o PostgreSQL carregado e o papel `analista` criado (Missão 04), defina no `.env` as senhas `ANALISTA_PASSWORD` e `METABASE_ADMIN_PASSWORD` e execute `missao-05-dashboard/01_subir_metabase.ps1` e depois `missao-05-dashboard/02_criar_dashboard.ps1`. O dashboard abre em http://localhost:3000, e as consultas de cada gráfico estão em `missao-05-dashboard/consultas/`.

## Tecnologias

- SQL e PowerShell
- PostgreSQL 16, MySQL 8.4, SQL Server 2022 e Oracle AI Database 26ai Free
- Metabase 0.65.8 (dashboard da Missão 05)
- Docker e Docker Compose
- Git e GitHub

Cada banco e cada ferramenta aparecem no relatório da missão em que foram usados.

## Missões

| # | Missão | Status |
|---|--------|--------|
| 01 | PostgreSQL: modelagem, carga dos dados, backup e restore com desastre simulado ([runbook](missao-01-postgresql/runbook-01-backup-restore.md)) | Concluída |
| 02 | PostgreSQL: consultas analíticas, views, plano de execução e índice ([relatório](missao-02-postgresql/relatorio-02-analise-e-desempenho.md)) | Concluída |
| 03 | MySQL, SQL Server e Oracle: mesma carga e mesmas consultas, com a tabela de diferenças entre dialetos ([relatório](missao-03-dialetos/relatorio-03-dialetos.md)) | Concluída |
| 04 | Runbooks de suporte em cada banco: acesso, permissões e backup básico ([relatório](missao-04-suporte/relatorio-04-suporte.md)) | Concluída |
| 05 | Dashboard de vendas no Metabase, alimentado pelas views da Missão 02 ([relatório](missao-05-dashboard/relatorio-05-dashboard.md)) | Concluída |

## Formato dos runbooks

Todos seguem o mesmo padrão: incidente, impacto, diagnóstico, procedimento de recuperação, tempo gasto, prevenção e lições aprendidas.

## Limitações

É um laboratório local, em Docker, com uma execução por medição: os tempos não representam um ambiente de produção. As limitações de cada missão estão no relatório correspondente.

## Autor

Lívio Emmanuel Silva Freire
[LinkedIn](https://linkedin.com/in/livio-emmanuel) | [GitHub](https://github.com/livioesf)

## Licença

MIT