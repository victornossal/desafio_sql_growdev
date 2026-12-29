/*
=========================================================================
BLOCO A - Exercício 1:
Listar os 20 pedidos com status delivered mais recentes, ordenados pela
data de entrega.

Comentário:
Adicionamos o critério de filtragem <> '' pois na coluna de data de 
entrega há '', e se a pergunta fosse os mais antigos, o valor de '' 
viria primeiro, gerando resultados errados.
=========================================================================
*/

SELECT
	ood.order_id,
	ood.order_status,
	ood.order_delivered_customer_date
FROM olist_orders_dataset ood
WHERE ood.order_status = 'delivered'
	AND ood.order_delivered_customer_date <> ''
ORDER BY ood.order_delivered_customer_date DESC
LIMIT 20;


/*
=========================================================================
BLOCO A - Exercício 2:
Listar todos os produtos de uma categoria específica (usando a tabela de 
tradução para filtrar pelo nome em português).

Comentário:
Consultamos as categorias na tabela de tradução, e selecionamos 
'casa_conforto_2'. 
Em seguida, listamos os produtos da categoria 'casa_conforto_2' a partir 
do filtro WHERE.
=========================================================================
*/

SELECT *
FROM product_category_name_translation pcnt;

SELECT
	opd.product_id,
	opd.product_category_name
FROM olist_products_dataset opd
WHERE opd.product_category_name = 'casa_conforto_2';


/*
=========================================================================
BLOCO A - Exercício 3:
Listar os métodos de pagamento distintos utilizados na base 
(SELECT DISTINCT payment_type).

Comentário:
Listamos os métodos de pagamento distintos com o uso de DISTINCT.
=========================================================================
*/

SELECT DISTINCT oopd.payment_type
FROM olist_order_payments_dataset oopd;


/*
=========================================================================
BLOCO A - Exercício 4:
Listar os produtos com peso (product_weight_g) acima de 10kg, ordenados 
do mais pesado para o mais leve.

Comentário:
Listamos os produtos acima de 10.000g (10kg), ordenados do mais pesado
ao mais leve.
=========================================================================
*/

SELECT
	opd.product_id,
	opd.product_weight_g
FROM olist_products_dataset opd
WHERE opd.product_weight_g > 10000
ORDER BY opd.product_weight_g DESC;

