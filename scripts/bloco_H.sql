/*
=========================================================================
BLOCO H - Exercício 1:
Criar a procedure/function sp_relatorio_vendedor(id_vendedor, data_inicio,
data_fim), que retorna faturamento, ticket médio e nota média de avaliação
do vendedor no período informado — sem alterar nenhum dado.

Comentário:
Criamos FUNCTION que retorna TABLE para leitura sem alterar dados.
Calculamos o faturamento e ticket médio por pedido distinto, em pedidos
'delivered' no período informado, e pré-agregamos a nota por pedido antes
de agrupar por vendedor (evitando peso excessivo de pedidos com vários
itens) e usamos LEFT JOIN para manter o vendedor sem avaliação.
=========================================================================
*/

CREATE OR REPLACE FUNCTION sp_relatorio_vendedor (
	id_vendedor VARCHAR(50),
	data_inicio DATE,
	data_fim DATE
)
RETURNS TABLE (
	seller_id VARCHAR,
	faturamento NUMERIC,
	ticket_medio NUMERIC,
	nota_media NUMERIC
)
LANGUAGE SQL
AS $$
	WITH faturamento_ticket AS (
		SELECT
			ooid.seller_id,
			ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento,
			ROUND((SUM(ooid.price)/NULLIF(COUNT(DISTINCT ood.order_id), 0))::NUMERIC, 2) AS ticket_medio
		FROM olist_orders_dataset ood
		JOIN olist_order_items_dataset ooid
			ON ooid.order_id = ood.order_id
		WHERE ood.order_status = 'delivered'
			AND ooid.seller_id = id_vendedor
			AND CAST(ood.order_purchase_timestamp AS DATE) BETWEEN data_inicio AND data_fim 
		GROUP BY ooid.seller_id
	),
	nota_por_pedido AS (
		SELECT
			ooid.seller_id,
			ood.order_id,
			AVG(oord.review_score) AS nota_pedido
		FROM olist_orders_dataset ood
		JOIN olist_order_items_dataset ooid
			ON ooid.order_id = ood.order_id
		JOIN olist_order_reviews_dataset oord
			ON oord.order_id = ood.order_id
		WHERE ood.order_status = 'delivered'
			AND ooid.seller_id = id_vendedor
			AND CAST(ood.order_purchase_timestamp AS DATE) BETWEEN data_inicio AND data_fim
		GROUP BY
			ooid.seller_id,
			ood.order_id
	),
	nota_por_vendedor AS (
		SELECT
			npp.seller_id,
			ROUND(AVG(npp.nota_pedido)::NUMERIC, 2) AS nota_media
		FROM nota_por_pedido npp
		GROUP BY npp.seller_id
	)
	SELECT
		ft.seller_id,
		ft.faturamento,
		ft.ticket_medio,
		npv.nota_media
	FROM faturamento_ticket ft
	LEFT JOIN nota_por_vendedor npv
		ON npv.seller_id = ft.seller_id;
$$;

-- Exemplo de consulta usando a function
SELECT *
FROM sp_relatorio_vendedor(
	'6d2f2e3b539480db1e0842b3a4e32e6e',
	'2017-01-01',
	'2017-12-31'
);


/*
=========================================================================
BLOCO H - Exercício 2:
Criar a procedure/function sp_relatorio_categoria(categoria, data_inicio,
data_fim), que retorna faturamento total e ticket médio da categoria de
produto no período informado.

Comentário:
Criamos FUNCTION retornando TABLE para leitura sem alterar dados.
Normalizamos categorias vazias ou nulas como 'sem_categoria' no SELECT,
WHERE e GROUP BY, filtramos pedidos 'delivered' no intervalo de datas
informado e calculamos o faturamento e ticket médio por pedido distinto
com NULLIF contra divisão por zero.
=========================================================================
*/

CREATE OR REPLACE FUNCTION sp_relatorio_categoria(
	categoria VARCHAR(50),
	data_inicio DATE,
	data_fim DATE
)
RETURNS TABLE (
	product_category_name VARCHAR,
	faturamento NUMERIC,
	ticket_medio NUMERIC
)
LANGUAGE SQL
AS $$
	SELECT
		COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS categoria,
		ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento,
		ROUND((SUM(ooid.price)/NULLIF(COUNT(DISTINCT ood.order_id), 0))::NUMERIC, 2) AS ticket_medio
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	JOIN olist_products_dataset opd
		ON opd.product_id = ooid.product_id
	WHERE ood.order_status = 'delivered'
		AND COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') = categoria
		AND CAST(ood.order_purchase_timestamp AS DATE) BETWEEN data_inicio AND data_fim
	GROUP BY COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria');
$$;

-- Exemplo de consulta usando a function
SELECT *
FROM sp_relatorio_categoria(
	'fashion_roupa_infanto_juvenil',
	'2016-09-04',
	'2018-10-17'
);

