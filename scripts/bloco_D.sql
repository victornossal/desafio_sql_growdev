/*
=========================================================================
BLOCO D - Exercício 1:
Clientes cujo gasto total está acima da média geral de gasto por cliente.

Comentário:
Agrupamos os gastos por customer_unique_id em pedidos entregues e usamos
HAVING com subquery para filtrar apenas clientes acima da média geral.
=========================================================================
*/

SELECT
	ocd.customer_unique_id,
	SUM(oopd.payment_value) AS total_gasto
FROM olist_orders_dataset ood
JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id
WHERE ood.order_status = 'delivered'
GROUP BY ocd.customer_unique_id
HAVING SUM(oopd.payment_value) > (
	SELECT
		SUM(oopd2.payment_value)/COUNT(DISTINCT ocd2.customer_unique_id)
	FROM olist_orders_dataset ood2
	JOIN olist_customers_dataset ocd2
		ON ocd2.customer_id = ood2.customer_id
	JOIN olist_order_payments_dataset oopd2
		ON oopd2.order_id = ood2.order_id
	WHERE ood2.order_status = 'delivered'
)
ORDER BY total_gasto DESC;


/*
=========================================================================
BLOCO D - Exercício 2:
Produtos que nunca receberam avaliação (NOT EXISTS / NOT IN).

Comentário:
Filtramos os produtos usando NOT EXISTS para manter apenas aqueles que
não aparecem em pedidos com avaliação registrada.
=========================================================================
*/

SELECT
	opd.product_id
FROM olist_products_dataset opd
WHERE NOT EXISTS (
	SELECT *
	FROM olist_orders_dataset ood2
	JOIN olist_order_items_dataset ooid2
		ON ooid2.order_id = ood2.order_id
	JOIN olist_order_reviews_dataset oord2
		ON oord2.order_id = ood2.order_id
	WHERE opd.product_id = ooid2.product_id
);


/*
=========================================================================
BLOCO D - Exercício 3:
Vendedores que venderam produtos de mais de 5 categorias diferentes
(subquery com COUNT(DISTINCT ...)).

Comentário:
Calculamos na subquery o total de categorias distintas por vendedor
(incluindo strings vazias '') e filtramos na consulta externa aqueles
com mais de 5 categorias (188 vendedores), ordenados em DESC.
=========================================================================
*/

SELECT
	tab.seller_id,
	tab.total_categorias
FROM (
	SELECT
		ooid.seller_id,
		COUNT(DISTINCT opd.product_category_name) AS total_categorias
	FROM olist_order_items_dataset ooid
	JOIN olist_products_dataset opd
		ON opd.product_id = ooid.product_id
	GROUP BY ooid.seller_id
) AS tab
WHERE tab.total_categorias > 5
ORDER BY tab.total_categorias DESC;


/*
=========================================================================
BLOCO D - Exercício 4:
Pedidos cujo valor de frete (freight_value) é maior que o valor total dos
itens do próprio pedido (subquery correlacionada comparando as duas somas).

Comentário:
Pré-agregamos os totais de itens e frete por pedido dentro de EXISTS
com correlação por order_id para evitar lentidão de uma subquery
correlacionada comparando duas somas.
=========================================================================
*/

SELECT
	ooid.order_id,
	SUM(ooid.price) AS total_itens,
	SUM(ooid.freight_value) AS total_frete
FROM olist_order_items_dataset ooid
WHERE EXISTS (
	SELECT *
	FROM (
		SELECT
			ooid2.order_id,
			SUM(ooid2.price) AS total_itens,
			SUM(ooid2.freight_value) AS total_frete
		FROM olist_order_items_dataset ooid2
		GROUP BY ooid2.order_id
		HAVING SUM(ooid2.freight_value) > SUM(ooid2.price)
	) AS tab
	WHERE tab.order_id = ooid.order_id
)
GROUP BY ooid.order_id;

