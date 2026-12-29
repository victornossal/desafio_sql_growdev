/*
=========================================================================
BLOCO B - Exercício 1:
Relatório com categoria do produto (traduzida), valor do item, cidade do 
vendedor.

Comentário:
Relacionamos os itens do pedido aos produtos, vendedores e tradução de
categorias via JOIN para exibir o que o enunciado pede. Com JOIN padrão,
itens sem categoria ou sem tradução ficam de fora.
Para incluí-los, basta usar LEFT JOIN na tabela de tradução.
=========================================================================
*/

SELECT
	pcnt.product_category_name_english,
	ooid.price,
	osd.seller_city
FROM olist_order_items_dataset ooid
JOIN olist_products_dataset opd
	ON opd.product_id = ooid.product_id
JOIN olist_sellers_dataset osd
	ON osd.seller_id = ooid.seller_id
LEFT JOIN product_category_name_translation pcnt
	ON pcnt.product_category_name = opd.product_category_name;


/*
=========================================================================
BLOCO B - Exercício 2:
Identificar pedidos com atraso na entrega, comparando data estimada com 
data real de entrega (join entre orders e customers).

Comentário:
Realizamos o JOIN entre pedidos e clientes por customer_id e filtramos
os pedidos com data de entrega posterior a estimada. Além disso, a data de
entrega possui '' mas não NULL, por isso adicionamos o filtro <> ''. Já
a data estimada, não possui '' nem NULL.
=========================================================================
*/

SELECT
	ood.order_id,
	ocd.customer_id,
	ood.order_delivered_customer_date,
	ood.order_estimated_delivery_date
FROM olist_orders_dataset ood
JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
WHERE ood.order_estimated_delivery_date < ood.order_delivered_customer_date
	AND ood.order_delivered_customer_date <> '';


/*
=========================================================================
BLOCO B - Exercício 3:
Listar pedidos e suas formas de pagamento, incluindo pedidos pagos em mais
de uma parcela (join entre orders e order_payments).

Comentário:
Relacionamos pedidos e pagamentos por order_id para exibir forma de
pagamento e número de parcelas. Um mesmo order_id pode aparecer mais de
uma vez quando há múltiplos registros de pagamento (payment_sequential).
=========================================================================
*/

SELECT
	ood.order_id,
	oopd.payment_type,
	oopd.payment_installments
FROM olist_orders_dataset ood
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id;


/*
=========================================================================
BLOCO B - Exercício 4:
Listar produtos junto com a categoria traduzida, incluindo produtos cuja 
categoria não possui tradução cadastrada 
(LEFT JOIN com product_category_name_translation).

Comentário:
Utilizamos LEFT JOIN a partir de olist_products_dataset para manter
todos os produtos, inclusive aqueles sem categoria preenchida ou sem
correspondência na tabela de tradução (exibindo NULL na tradução).
=========================================================================
*/

SELECT
	opd.product_id,
	opd.product_category_name,
	pcnt.product_category_name_english
FROM olist_products_dataset opd
LEFT JOIN product_category_name_translation pcnt
	ON pcnt.product_category_name = opd.product_category_name;


/*
=========================================================================
BLOCO B - Exercício 5:
Identificar pedidos em que o cliente e o vendedor são do mesmo estado
(join entre customers, orders, order_items e sellers).

Comentário:
Relacionamos pedidos, clientes, itens e vendedores e filtramos os
registros em que o estado do cliente é igual ao do vendedor. Como um
pedido pode ter vários itens e vendedores, manter sem DISTINCT exibe cada
ocorrência correspondente (podendo repetir o order_id caso haja mais de
um vendedor/item do mesmo estado do cliente).
=========================================================================
*/

SELECT
	ood.order_id,
	ocd.customer_state,
	osd.seller_state
FROM olist_orders_dataset ood
JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
JOIN olist_sellers_dataset osd
	ON osd.seller_id = ooid.seller_id
WHERE ocd.customer_state = osd.seller_state;

