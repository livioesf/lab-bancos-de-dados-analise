-- Pergunta: quais estados concentram a receita?
SELECT estado, receita FROM vw_receita_por_estado ORDER BY ranking LIMIT 10;
