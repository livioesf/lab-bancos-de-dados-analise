# Relatório 05: dashboard de vendas no Metabase

**Ambiente:** Metabase v0.65.8 em Docker, conectado ao PostgreSQL 16 | **Base:** Olist | **Data:** 18/12/2026

## Resumo

O dashboard reúne 9 cartões que respondem a 9 perguntas de negócio sobre as vendas da Olist. Ele é alimentado pelas views da Missão 02 (e por uma consulta direta à tabela de pedidos), conectado ao PostgreSQL com o usuário somente leitura `analista` da Missão 04, e foi criado por script pela API do Metabase. Os números dos quatro indicadores são idênticos aos conferidos nos quatro bancos.

![Dashboard de vendas no Metabase](img/01-visao-geral.png)

## Perguntas de negócio, gráficos e consultas

| Pergunta | Gráfico | Consulta | Resultado conferido |
|----------|---------|----------|---------------------|
| Quanto faturamos com os pedidos entregues? | Indicador | `consultas/kpi_receita_total.sql` | R$ 15.422.461,77 |
| Quantos pedidos foram entregues? | Indicador | `consultas/kpi_pedidos_entregues.sql` | 96.477 |
| Qual o ticket médio por pedido entregue? | Indicador | `consultas/kpi_ticket_medio.sql` | R$ 159,86 |
| Que percentual das entregas chegou depois da data estimada? | Indicador | `consultas/kpi_pct_atrasos.sql` | 8,11% |
| Como a receita evolui mês a mês? | Linha | `consultas/receita_mensal.sql` | 22 meses |
| Como os pedidos entregues evoluem mês a mês? | Barras | `consultas/pedidos_mensal.sql` | 22 meses |
| Quais estados concentram a receita? | Barras | `consultas/receita_por_estado.sql` | 10 estados |
| Quais categorias mais faturam (receita dos itens, sem frete)? | Barras horizontais | `consultas/top_categorias.sql` | 10 categorias |
| Qual a situação dos pedidos? | Barras horizontais | `consultas/pedidos_por_status.sql` | 8 status |

A receita dos indicadores é o valor pago pelos pedidos entregues (inclui frete); a das categorias considera só os itens.

## Como foi montado

- **Metabase** em Docker (perfil `metabase` do `docker-compose.yml`), versão fixa v0.65.8, acessível só no computador local (`127.0.0.1:3000`), com os dados do aplicativo em um volume.
- **Conexão** com o banco `olist` do PostgreSQL pelo usuário `analista` (somente leitura, criado na Missão 04). A senha desse usuário e a do administrador do Metabase ficam no `.env`, que não vai para o Git.
- **Scripts:** `01_subir_metabase.ps1` (senhas, serviço no compose, Metabase no ar, configuração inicial) e `02_criar_dashboard.ps1` (conecta o banco, cria os cartões a partir dos arquivos `.sql`, monta o dashboard e confere os números). O SQL de cada cartão é enviado sem os comentários (que vão para a descrição do cartão) e sem o ponto e vírgula final.

## Validação

A execução do `02_criar_dashboard.ps1` criou 9 cartões de 9 e conferiu os resultados contra os valores já validados nos quatro bancos: os quatro indicadores deram o mesmo valor, e os gráficos retornaram 22, 22, 10, 10 e 8 linhas. A saída completa está em `evidencias/criar_dashboard.txt`.

## Lições aprendidas

- O endpoint de configuração inicial do Metabase criou o administrador, mas não adicionou o banco `olist`; a conexão foi feita pela rota própria de bancos.
- O `Invoke-RestMethod` do PowerShell 5.1 ficou sem resposta ao criar os cartões dentro do script, embora a mesma chamada funcionasse isolada. A causa não foi identificada; o `curl.exe` com tempo limite em todas as chamadas resolveu e passou a ser usado no script.
- O Metabase recria o banco de exemplo (`Sample Database`) a cada reinício, e o script o remove de novo.
- A sincronização do banco é assíncrona: o script espera o estado `complete` antes de criar os cartões.

## Limitações

- O dashboard e os usuários ficam no volume do Metabase, com o banco interno padrão do aplicativo, adequado ao laboratório; o script recria os cartões e o dashboard a partir do repositório.
- O administrador do laboratório (`admin@example.com`) tem a senha guardada no `.env`; em ambiente real, usar um e-mail e um acesso próprios.
- Não há atualização agendada, alertas nem filtros interativos.
- O print do dashboard foi gerado com o Edge em modo headless, a partir de um link público temporário do Metabase, desligado em seguida.
- Os dados da Olist seguem a licença CC BY-NC-SA 4.0 e não são redistribuídos neste repositório.

## Como reproduzir

Com o PostgreSQL carregado (Missão 01), o papel `analista` criado (Missão 04) e o Docker Desktop ativo, execute na raiz do repositório:

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\missao-05-dashboard\01_subir_metabase.ps1`

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\missao-05-dashboard\02_criar_dashboard.ps1`

O dashboard abre em `http://localhost:3000`, com o e-mail `admin@example.com` e a senha da variável `METABASE_ADMIN_PASSWORD` do `.env`.