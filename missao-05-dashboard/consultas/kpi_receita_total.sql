-- Pergunta: quanto faturamos com os pedidos entregues? (receita = valor pago, inclui frete)
SELECT ROUND(SUM(receita), 2) AS receita_total FROM vw_receita_mensal;
