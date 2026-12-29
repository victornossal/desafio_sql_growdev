/*
=========================================================================
BLOCO I - Exercício 1:
Ranking (RANK()) dos vendedores por faturamento dentro de cada estado.

Comentário:
Após validar que cada vendedor pertence a um único estado, agrupamos
pedidos 'delivered' por vendedor e estado, calculamos o faturamento
arredondado e aplicamos RANK() particionado por estado em ordem
decrescente de faturamento. O ORDER BY final organiza a saída.
=========================================================================
*/

SELECT
	ooid.seller_id,
	osd.seller_state,
	ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento,
	RANK () OVER (
		PARTITION BY osd.seller_state
		ORDER BY SUM(ooid.price) DESC
	) AS ranking
FROM olist_orders_dataset ood
JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
JOIN olist_sellers_dataset osd
	ON osd.seller_id = ooid.seller_id
WHERE ood.order_status = 'delivered'
GROUP BY
	ooid.seller_id,
	osd.seller_state
ORDER BY
	osd.seller_state,
	ranking;


/*
=========================================================================
BLOCO I - Exercício 2:
Faturamento mensal acumulado (SUM(...) OVER (ORDER BY ...)) por vendedor.

Comentário:
Agregamos o faturamento mensal por vendedor em pedidos 'delivered' via
CTE e aplicamos a função de janela para calcular o faturamento acumulado
mês a mês por vendedor, com ORDER BY no final.
=========================================================================
*/

WITH faturamento_mensal AS (
	SELECT
		ooid.seller_id,
		TO_CHAR(CAST(ood.order_purchase_timestamp AS DATE), 'YYYY-MM') AS ano_mes,
		ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY
		ooid.seller_id,
		ano_mes
)
SELECT
	fm.seller_id,
	fm.ano_mes,
	fm.faturamento,
	SUM(fm.faturamento) OVER (
		PARTITION BY fm.seller_id
		ORDER BY fm.ano_mes
	) AS faturamento_acumulado
FROM faturamento_mensal fm
ORDER BY
	fm.seller_id,
	fm.ano_mes;


/*
=========================================================================
BLOCO I - Exercício 3:
Percentual de participação de cada vendedor no faturamento total do seu
estado (SUM(...) OVER (PARTITION BY estado)).

Comentário:
Calculamos o faturamento por vendedor em pedidos 'delivered' na CTE e
usamos a função de janela sem ORDER BY interno para obter o total do
estado, com esses dois valores calculamos o percentual de participação.
Arredondamos para 4 casas para evitar que vendedores com pequena
participação apareçam zerados.
=========================================================================
*/

WITH faturamento_por_vendedor AS (
	SELECT
		ooid.seller_id,
		osd.seller_state,
		ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	JOIN olist_sellers_dataset osd
		ON osd.seller_id = ooid.seller_id
	WHERE ood.order_status = 'delivered'
	GROUP BY
		ooid.seller_id,
		osd.seller_state
)
SELECT
	fpv.seller_id,
	fpv.seller_state,
	fpv.faturamento,
	SUM(fpv.faturamento) OVER (
		PARTITION BY fpv.seller_state
	) AS faturamento_estado,
	ROUND((fpv.faturamento / NULLIF(
		SUM(fpv.faturamento) OVER (
			PARTITION BY fpv.seller_state
		)
	, 0) * 100), 4) AS percentual
FROM faturamento_por_vendedor fpv
ORDER BY
	fpv.seller_state,
	fpv.faturamento DESC;


/*
=========================================================================
BLOCO I - Exercício 4:
Variação de faturamento de um mês para o outro por vendedor, usando LAG().

Comentário:
Na CTE faturamento_mensal, agregamos o faturamento mensal por vendedor
em pedidos 'delivered' e usamos LAG() particionado por seller_id e
ordenado por ano_mes para obter o faturamento do mês anterior. No SELECT
principal, calculamos a variação percentual arredondada em 2 casas com
NULLIF para evitar divisão por zero e ordenamos por vendedor e mês.
=========================================================================
*/

WITH faturamento_mensal AS (
	SELECT
		ooid.seller_id,
		TO_CHAR(CAST(ood.order_purchase_timestamp AS DATE), 'YYYY-MM') AS ano_mes,
		ROUND(SUM(ooid.price)::NUMERIC, 2) AS faturamento,
		LAG(ROUND(SUM(ooid.price)::NUMERIC, 2)) OVER (
			PARTITION BY ooid.seller_id
			ORDER BY TO_CHAR(CAST(ood.order_purchase_timestamp AS DATE), 'YYYY-MM')
		) AS faturamento_anterior
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY
		ooid.seller_id,
		ano_mes
)
SELECT
	fm.seller_id,
	fm.ano_mes,
	fm.faturamento,
	ROUND(
		((fm.faturamento - fm.faturamento_anterior) / NULLIF(fm.faturamento_anterior, 0))
	* 100, 2) AS var_percentual
FROM faturamento_mensal fm
ORDER BY
	fm.seller_id,
	fm.ano_mes;

