# Teste de reprodução em um clone novo

**Data:** 18/12/2026 | **Commit testado:** 6fac0d6 (branch main, clonado do GitHub) | **Ambiente:** Windows, Docker version 29.9.3, build 5457199, PowerShell 5.1.26100.10248

## Método

O repositório foi clonado do GitHub em uma pasta nova, como um projeto Docker Compose separado (volumes novos). Os CSV da Olist foram copiados da pasta `dados` do projeto original (equivale a baixá-los do Kaggle) e o `.env` foi criado a partir do `.env.example`, com senhas aleatórias. Os passos foram executados como descrito no README, na mesma ordem, e cada resultado foi conferido contra os valores já validados nos quatro bancos. Ao final, o ambiente de teste foi removido e o projeto original foi religado.

## Resultado

| Passo | Resultado | Observação |
|-------|-----------|------------|
| Passo 1 do README: git clone do GitHub | OK | commit 6fac0d6 |
| Passo 2 do README: CSVs da Olist na pasta dados (copiados do projeto original) | OK | 9 arquivos CSV |
| Passo 3 do README: .env criado a partir do exemplo, com senhas proprias | OK |  |
| Passo 4 do README: docker compose up -d | OK |  |
| Passo 5 do README: 01_criar_tabelas.sql | OK | 0,2 s |
| Passo 5 do README: 02_carregar_dados.sql | OK | 5,3 s |
| Passo 5 do README: 03_chaves_estrangeiras.sql | OK | 0,5 s |
| Passo 6 do README: as nove contagens iguais as validadas nos quatro bancos | OK | 9 tabelas conferidas |
| Missao 02: os cinco scripts em ordem | OK | 5 scripts |
| Missao 02: receita total igual a validada (15422461.77) e indice criado | OK | receita 15422461.77; indices 1 |
| Missao 04 (PostgreSQL): executar_postgresql.ps1, analista le 99441, order_reviews 99224 e 6 chaves estrangeiras | OK | papel 1; analista le 99441; reviews 99224; FKs 6 |
| Missao 05: 01_subir_metabase.ps1 (Metabase no ar e configuracao inicial) | OK |  |
| Missao 05: 02_criar_dashboard.ps1 (9 cartoes e numeros conferidos) | OK | 7 conferencias OK |
| Projeto original religado: PostgreSQL com 99441 pedidos | OK | pedidos 99441 |

**RESULTADO: APROVADO**

## Escopo e limites

- Cobre a Missão 01, a Missão 02, a parte PostgreSQL da Missão 04 e a Missão 05.
- Não repete as Missões 03 e 04 no MySQL, no SQL Server e no Oracle: elas foram executadas pelos scripts do repositório, e as saídas estão nas pastas `evidencias/`.
- Os CSV foram copiados de uma pasta local, e não baixados do Kaggle (o download exige login).