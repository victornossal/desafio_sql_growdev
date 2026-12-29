/*
=========================================================================
BLOCO C - Exercício 1:
Faturamento total por estado do cliente.

Comentário:
Relacionamos pedidos, clientes e pagamentos para somar payment_value por
estado do cliente, considerando apenas pedidos com status 'delivered' e
ordenado do maior para o menor faturamento.
=========================================================================
*/

SELECT
	ocd.customer_state,
	SUM(oopd.payment_value) AS faturamento_total
FROM olist_orders_dataset ood
JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id
WHERE ood.order_status = 'delivered'
GROUP BY ocd.customer_state
ORDER BY faturamento_total DESC;


/*
=========================================================================
BLOCO C - Exercício 2:
Top 10 vendedores por faturamento.

Comentário:
Relacionamos itens de pedido e pedidos filtrando status 'delivered',
agrupamos por vendedor e somamos o valor dos itens (price, sem frete),
ordenando do maior para o menor e limitando aos 10 primeiros.
=========================================================================
*/

SELECT
	ooid.seller_id,
	SUM(price) AS total_faturamento
FROM olist_orders_dataset ood
JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
WHERE ood.order_status = 'delivered'
GROUP BY ooid.seller_id
ORDER BY total_faturamento DESC
LIMIT 10;


/*
=========================================================================
BLOCO C - Exercício 3:
Ticket médio por categoria de produto.

Comentário:
Calculamos o preço médio por item vendido (price, sem frete) por
categoria em pedidos 'delivered', convertendo '' para NULL com NULLIF e
substituindo nulos/vazios por 'sem_categoria' via COALESCE. O resultado é
arredondado para 2 casas decimais com ::NUMERIC e ROUND e ordenado do
maior para o menor ticket médio.
=========================================================================
*/

SELECT
	COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS category,
	ROUND((SUM(ooid.price)/COUNT(*))::NUMERIC, 2) AS ticket_medio
FROM olist_orders_dataset ood
JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
JOIN olist_products_dataset opd
	ON opd.product_id = ooid.product_id
WHERE ood.order_status = 'delivered'
GROUP BY category
ORDER BY ticket_medio DESC;


/*
=========================================================================
BLOCO C - Exercício 4:
Vendedores com nota média de avaliação abaixo de 3 (HAVING AVG(...) < 3).

Comentário:
Relacionamos pedidos, itens e avaliações, agrupamos por vendedor,
calculamos a média de review_score arredondada em 2 casas decimais e
filtramos com HAVING AVG(...) < 3. Na base da Olist, a avaliação é
associada ao pedido, então pedidos com múltiplos itens ou múltiplas
avaliações podem multiplicar ou combinar notas no cálculo por vendedor.
Para não inflar a nota média, o ideal é pré-agregar por vendedor e pedido
em uma CTE, conforme apresentado no README.md.
=========================================================================
*/

SELECT
	ooid.seller_id,
	ROUND(AVG(oord.review_score), 2) AS avg_review
FROM olist_orders_dataset ood
JOIN olist_order_items_dataset ooid
	ON ooid.order_id = ood.order_id
JOIN olist_order_reviews_dataset oord
	ON oord.order_id = ood.order_id
GROUP BY ooid.seller_id
HAVING AVG(oord.review_score) < 3
ORDER BY avg_review DESC;


/*
=========================================================================
BLOCO C - Exercício 5:
Quantidade de pedidos por forma de pagamento (GROUP BY payment_type).

Comentário:
Relacionamos pedidos e pagamentos, agrupamos por tipo de pagamento e
usamos COUNT(DISTINCT ood.order_id) para não inflar a contagem quando
um pedido possui várias linhas para um tipo de pagamento, ordenando
do maior para o menor.
=========================================================================
*/

SELECT
	oopd.payment_type,
	COUNT(DISTINCT ood.order_id) AS total_pedidos
FROM olist_orders_dataset ood
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id
GROUP BY oopd.payment_type
ORDER BY total_pedidos DESC;


/*
=========================================================================
BLOCO C - Exercício 6:
Peso médio dos produtos por categoria.

Comentário:
Agrupamos pela categoria tratada (convertendo '' para 'sem_categoria') e
calculamos o peso médio arredondado em 2 casas decimais e ordenamos por
categoria.
=========================================================================
*/

SELECT
	COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS category,
	ROUND(AVG(opd.product_weight_g), 2) AS avg_weight_g
FROM olist_products_dataset opd
GROUP BY category
ORDER BY category;


/*
=========================================================================
BLOCO C - Exercício 7:
Número médio de parcelas (AVG(payment_installments)) por categoria de
produto.

Comentário:
Relacionamos itens, produtos e pagamentos, tratamos categorias vazias
como 'sem_categoria' e calculamos a média de parcelas em 2 casas decimais.
Para não inflar o número médio de parcelas devido a pedidos com múltiplos
itens ou formas de pagamento, é possível pré-agregar com uma CTE, conforme
apresentado no README.md.
=========================================================================
*/

SELECT
	COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS category,
	ROUND(AVG(oopd.payment_installments), 2) AS avg_installments
FROM olist_order_items_dataset ooid
JOIN olist_products_dataset opd
	ON opd.product_id = ooid.product_id
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ooid.order_id
GROUP BY category
ORDER BY category;

