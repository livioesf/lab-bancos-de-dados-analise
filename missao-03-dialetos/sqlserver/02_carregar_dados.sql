-- Missao 03 (SQL Server 2022): carga dos CSVs com BULK INSERT (o servidor le o arquivo dentro do container)
-- No Linux a opcao CODEPAGE nao e suportada: o banco usa collation UTF-8 e os bytes do arquivo entram sem conversao.
-- FORMAT = CSV trata aspas e quebras de linha dentro de campos; KEEPNULLS mantem campos vazios como NULL.

BULK INSERT customers FROM '/dados/olist_customers_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT sellers FROM '/dados/olist_sellers_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT geolocation FROM '/dados/olist_geolocation_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT product_category_translation FROM '/dados/product_category_name_translation.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT products FROM '/dados/olist_products_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT orders FROM '/dados/olist_orders_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT order_items FROM '/dados/olist_order_items_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
BULK INSERT order_payments FROM '/dados/olist_order_payments_dataset.csv' WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);
GO
-- order_reviews: ver 02b_carregar_reviews.sql (o leitor de CSV falhou neste arquivo)


