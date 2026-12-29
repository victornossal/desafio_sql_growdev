/*
=========================================================================
BLOCO G - Exercício 1:
Criar a view vw_pedidos_completos, consolidando pedido, cliente, itens,
pagamento e vendedor, para servir de base a consultas analíticas futuras.

Comentário:
Parte de pedidos com LEFT JOIN para clientes, itens, pagamentos e
vendedores, preservando os pedidos mesmo sem correspondência nas tabelas
complementares.
CUIDADO: Como itens e pagamentos são 1:N em relação ao pedido, pedidos
com múltiplos itens e pagamentos geram linhas combinadas!
=========================================================================
*/

CREATE OR REPLACE VIEW vw_pedidos_completos AS
SELECT
	ood.order_id,
	ood.customer_id,
	ood.order_status,
	ood.order_purchase_timestamp,
	ood.order_approved_at,
	ood.order_delivered_carrier_date,
	ood.order_delivered_customer_date,
	ood.order_estimated_delivery_date,
	ocd.customer_unique_id,
	ocd.customer_zip_code_prefix,
	ocd.customer_city,
	ocd.customer_state,
	ooid.order_item_id,
	ooid.product_id,
	ooid.seller_id,
	ooid.shipping_limit_date,
	ooid.price,
	ooid.freight_value,
	oopd.payment_sequential,
	oopd.payment_type,
	oopd.payment_installments,
	oopd.payment_value,
	osd.seller_zip_code_prefix,
	osd.seller_city,
	osd.seller_state
FROM olist_orders_dataset ood
LEFT JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
LEFT JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
LEFT JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id
LEFT JOIN olist_sellers_dataset osd
	ON osd.seller_id = ooid.seller_id;


/*
=========================================================================
BLOCO G - Exercício 2:
Criar a view vw_avaliacoes_categoria, consolidando nota média e volume de
avaliações por categoria de produto.

Comentário:
Normaliza categorias vazias ou nulas como 'sem_categoria'. A CTE
avaliacoes_por_categoria consolida por categoria e review_id para não
inflar a nota média em pedidos com vários itens, e a consulta final
calcula o volume e a nota média arredondada em 2 casas por categoria.
=========================================================================
*/

CREATE OR REPLACE VIEW vw_avaliacoes_categoria AS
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
)
SELECT
	apc.categoria,
	COUNT(apc.review_id) AS volume,
	ROUND(AVG(apc.review_score), 2) AS nota_media
FROM avaliacoes_por_categoria apc
GROUP BY apc.categoria;

