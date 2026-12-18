-- Pergunta: quais categorias de produto mais faturam? (receita dos itens, sem frete)
SELECT categoria, receita_itens FROM vw_top_categorias ORDER BY receita_itens DESC LIMIT 10;
