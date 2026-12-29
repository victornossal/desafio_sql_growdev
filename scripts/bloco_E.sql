/*
=========================================================================
BLOCO E - Exercício 1:
Classificar pedidos por prazo de entrega: "adiantado", "no prazo" ou 
"atrasado" (comparando data real x estimada).

Comentário:
Filtramos datas de entrega não vazias, convertemos para DATE para ignorar
o horário e usamos CASE WHEN para classificar entre adiantado, no prazo
e atrasado.
=========================================================================
*/

SELECT
	ood.order_id,
	CAST(ood.order_delivered_customer_date AS DATE) AS data_real,
	CAST(ood.order_estimated_delivery_date AS DATE) AS data_estimada,
	CASE
		WHEN CAST(ood.order_delivered_customer_date AS DATE) < CAST(ood.order_estimated_delivery_date AS DATE) THEN 'adiantado'
		WHEN CAST(ood.order_delivered_customer_date AS DATE) = CAST(ood.order_estimated_delivery_date AS DATE) THEN 'no prazo'
		ELSE 'atrasado'
	END AS classificacao
FROM olist_orders_dataset ood
WHERE ood.order_delivered_customer_date <> '';


/*
=========================================================================
BLOCO E - Exercício 2:
Classificar clientes por faixa de gasto total: "bronze", "prata", "ouro".

Comentário:
Agrupamos por customer_unique_id em pedidos entregues, somamos o valor
pago e usamos CASE WHEN para classificar em bronze (até 100), prata
(até 500) e ouro (acima de 500).
=========================================================================
*/

SELECT
	ocd.customer_unique_id,
	SUM(oopd.payment_value) AS total_gasto,
	CASE
		WHEN SUM(oopd.payment_value) <= 100 THEN 'bronze'
		WHEN SUM(oopd.payment_value) <= 500 THEN 'prata'
		ELSE 'ouro'
	END AS faixa_gasto
FROM olist_orders_dataset ood
JOIN olist_customers_dataset ocd
	ON ocd.customer_id = ood.customer_id
JOIN olist_order_payments_dataset oopd
	ON oopd.order_id = ood.order_id
WHERE ood.order_status = 'delivered'
GROUP BY ocd.customer_unique_id
ORDER BY total_gasto DESC;


/*
=========================================================================
BLOCO E - Exercício 3:
Classificar produtos por faixa de peso: "leve", "médio", "pesado"
(com base em product_weight_g).

Comentário:
Filtramos product_weight_g não nulo (2 produtos nulos na base) e usamos
CASE WHEN para classificar em leve (até 1000g), médio (até 5000g) e
pesado (acima de 5000g).
=========================================================================
*/

SELECT
	opd.product_id,
	opd.product_weight_g,
	CASE
		WHEN opd.product_weight_g <= 1000 THEN 'leve'
		WHEN opd.product_weight_g <= 5000 THEN 'médio'
		ELSE 'pesado'
	END AS faixa_peso
FROM olist_products_dataset opd
WHERE opd.product_weight_g IS NOT NULL;


/*
=========================================================================
BLOCO E - Exercício 4:
Classificar pagamentos como "à vista" ou "parcelado", e dentro de
parcelado sinalizar parcelamentos longos (payment_installments > 6).

Comentário:
Agrupamos por pedido e usamos MAX(payment_installments) para evitar
repetição de pedidos com múltiplas linhas de pagamento e classificamos
cada pedido pelo seu tipo de parcelamento.
Seria possível ter feito o CASE WHEN aninhado.
=========================================================================
*/

SELECT
	oopd.order_id,
	CASE
		WHEN MAX(oopd.payment_installments) = 1 THEN 'à vista'
		WHEN MAX(oopd.payment_installments) <= 6 THEN 'parcelado'
		ELSE 'parcelamento longo'
	END AS classificacao
FROM olist_order_payments_dataset oopd
GROUP BY oopd.order_id
ORDER BY oopd.order_id;

