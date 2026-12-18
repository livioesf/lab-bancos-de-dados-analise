-- Pergunta: qual o ticket medio por pedido entregue?
SELECT ROUND(SUM(receita) / SUM(pedidos), 2) AS ticket_medio FROM vw_receita_mensal;
