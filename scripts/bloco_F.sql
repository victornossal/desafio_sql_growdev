/*
=========================================================================
BLOCO F - Exercício 1:
Construir uma CTE de faturamento mensal por estado e, a partir dela,
calcular a variação percentual de um mês para o outro.

Comentário:
A CTE faturamento_mensal agrega o faturamento por estado e ano_mes em
pedidos 'delivered'. Foi utilizado order_purchase_timestamp, pois não
possui valores nulos e nem strings vazias. Na consulta principal, o
LAG particionado por customer_state e ordenado por ano_mes busca o mês
anterior, NULLIF evita divisão por zero e ROUND arredonda os valores.
=========================================================================
*/

WITH faturamento_mensal AS (
	SELECT
		ocd.customer_state,
		TO_CHAR(CAST(ood.order_purchase_timestamp AS TIMESTAMP), 'YYYY-MM') AS ano_mes,
		SUM(oopd.payment_value) AS faturamento
	FROM olist_orders_dataset ood
	JOIN olist_customers_dataset ocd
		ON ocd.customer_id = ood.customer_id
	JOIN olist_order_payments_dataset oopd
		ON oopd.order_id = ood.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY
		ocd.customer_state,
		ano_mes
)
SELECT
	fm.customer_state,
	fm.ano_mes,
	ROUND(fm.faturamento::NUMERIC, 2) AS faturamento,
	ROUND(
	LAG(fm.faturamento) OVER (
		PARTITION BY fm.customer_state
		ORDER BY fm.ano_mes
		)::NUMERIC, 2
	) AS faturamento_anterior,
	ROUND( 
		(
			(
				fm.faturamento - LAG(fm.faturamento) OVER (
					PARTITION BY fm.customer_state
					ORDER BY fm.ano_mes
				)
			) /
			NULLIF(
				LAG(fm.faturamento) OVER (
					PARTITION BY fm.customer_state
					ORDER BY fm.ano_mes
				)
				, 0
			)
		)::NUMERIC * 100
		,2
	) AS var_percentual
FROM faturamento_mensal fm;


/*
=========================================================================
BLOCO F - Exercício 2:
Construir uma CTE com volume de avaliações e nota média por categoria de
produto, usada para identificar as categorias com pior reputação 
(nota média mais baixa e volume relevante de avaliações).

Comentário:
Normalizamos categorias vazias para 'sem_categoria'. A CTE
avaliacoes_por_categoria consolida por categoria e review_id para não
inflar a nota média quando há múltiplos itens ou múltiplas linhas no
mesmo pedido. Em seguida, volume_nota_avaliacoes calcula o volume e a
nota média por categoria. Na consulta principal, filtramos volume >= 50
e ordenamos da menor nota média para o maior volume.
=========================================================================
*/

WITH avaliacoes_por_categoria AS (
	SELECT
		COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS categoria,
		oord.review_id,
		AVG(oord.review_score) AS review_score
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	JOIN olist_products_dataset opd
		ON opd.product_id = ooid.product_id
	JOIN olist_order_reviews_dataset oord
		ON oord.order_id = ood.order_id
	GROUP BY
		COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria'),
		oord.review_id
),
volume_nota_avaliacoes AS (
	SELECT
		apc.categoria,
		COUNT(apc.review_id) AS volume,
		ROUND(AVG(apc.review_score), 2) AS nota_media
	FROM avaliacoes_por_categoria apc
	GROUP BY apc.categoria
)
SELECT *
FROM volume_nota_avaliacoes vna
WHERE vna.volume >= 50
ORDER BY
	vna.nota_media ASC,
	vna.volume DESC;


/*
=========================================================================
BLOCO F - Exercício 3:
Construir uma CTE de frete médio por estado do cliente, usada para
comparar cada estado com a média geral de frete.

Comentário:
A consulta 1 calcula a média de frete por item em pedidos 'delivered'
e compara com a média simples entre os estados.
A consulta 2 soma o frete por pedido antes de tirar a média, e depois
compara com a média global.
=========================================================================
*/

-- Consulta 1: por item
WITH frete_medio_por_estado AS (
	SELECT
		ocd.customer_state,
		ROUND(AVG(ooid.freight_value)::NUMERIC, 2) AS frete_medio
	FROM olist_orders_dataset ood
	JOIN olist_customers_dataset ocd
		ON ocd.customer_id = ood.customer_id
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY ocd.customer_state
)
SELECT
	fmpe.customer_state,
	fmpe.frete_medio,
	ROUND(
		(
		SELECT AVG(fmpe2.frete_medio)
		FROM frete_medio_por_estado fmpe2
		)::NUMERIC, 2
	) AS frete_medio_geral
FROM frete_medio_por_estado fmpe
ORDER BY fmpe.customer_state;

-- Consulta 2: por pedido
WITH frete_total_por_pedido AS (
	SELECT
		ood.order_id,
		ocd.customer_state,
		SUM(ooid.freight_value) AS total_frete
	FROM olist_orders_dataset ood
	JOIN olist_customers_dataset ocd
		ON ocd.customer_id = ood.customer_id
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY
		ood.order_id,
		ocd.customer_state
)
SELECT
	ftpp.customer_state,
	ROUND(AVG(ftpp.total_frete)::NUMERIC, 2) AS frete_medio,
	ROUND(
		(
		SELECT AVG(ftpp2.total_frete)
		FROM frete_total_por_pedido ftpp2
		)::NUMERIC, 2
	) AS frete_medio_geral
FROM frete_total_por_pedido ftpp
GROUP BY ftpp.customer_state
ORDER BY ftpp.customer_state;

