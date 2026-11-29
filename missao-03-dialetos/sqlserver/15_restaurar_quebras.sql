-- Missao 03 (SQL Server 2022): devolve as quebras de linha das avaliacoes
-- Causa observada: linhas em branco consecutivas dentro dos comentarios foram fundidas (CR LF CR LF virou CR LF) na carga.
-- Solucao: o arquivo intermediario troca as quebras dentro das aspas por <CR> e <LF>; aqui elas voltam a ser quebras de verdade.
SET NOCOUNT ON;
UPDATE order_reviews SET review_comment_message = REPLACE(REPLACE(review_comment_message, '<CR>', CHAR(13)), '<LF>', CHAR(10)) WHERE review_comment_message LIKE '%<CR>%' OR review_comment_message LIKE '%<LF>%';
UPDATE order_reviews SET review_comment_title = REPLACE(REPLACE(review_comment_title, '<CR>', CHAR(13)), '<LF>', CHAR(10)) WHERE review_comment_title LIKE '%<CR>%' OR review_comment_title LIKE '%<LF>%';
GO
