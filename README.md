# Desafio SQL Growdev

**Autor: Victor A. M. Nossal**

Este repositório contém a resolução do desafio de SQL da Growdev, que foi desenvolvido com o intuito de simular uma situação próxima à realidade do mercado de trabalho, na qual é preciso lidar com uma base de dados existente, compreender sua estrutura e transformar os dados disponíveis em respostas para questões de negócio.

A base de dados utilizada foi a [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (aproximadamente 100 mil pedidos entre 2016 e 2018).

Os exercícios resolvidos estão na pasta `scripts/` (`bloco_A.sql` a `bloco_I.sql`).

## Metodologia

A metodologia utilizada para resolver o desafio consistiu em três etapas:

1. **Diagnóstico e mapeamento do banco de dados:** Inicialmente, o objetivo foi entender a estrutura das tabelas e seus relacionamentos, os tipos de dados, a existência de dados nulos ou strings vazias, e as cardinalidades.
2. **Modelagem lógica:** Em seguida, foi feito o desenho do modelo lógico a partir dos relacionamentos inferidos na etapa anterior, servindo de guia para as consultas.
   ![Atenção: As cardinalidades apresentadas são referentes ao recorte dessa base de dados!](docs/modelo_logico.jpg)
   
   **Atenção:** As cardinalidades apresentadas são referentes ao recorte dessa base de dados!
1. **Resolução dos exercícios e validação:** Por fim, foram resolvidos os exercícios do bloco A ao I com checagem dos resultados através de consultas. 

## Ferramentas utilizadas

- draw.io: Mapeamento visual do modelo lógico e das cardinalidades entre as tabelas.
- PostgreSQL (local): Sistema Gerenciador de Banco de Dados Relacional (SGBDR) utilizado.
- DBeaver Community: Interface gráfica para exploração da base e desenvolvimento dos scripts SQL.

## Estrutura do repositório

- docs/
  - [modelo_logico.drawio](docs/modelo_logico.drawio): Diagrama editável do modelo lógico no draw.io.
  - [modelo_logico.jpg](docs/modelo_logico.jpg): Imagem do modelo lógico.
- scripts/
  - [bloco_A.sql](scripts/bloco_A.sql)
  - [bloco_B.sql](scripts/bloco_B.sql)
  - [bloco_C.sql](scripts/bloco_C.sql)
  - [bloco_D.sql](scripts/bloco_D.sql)
  - [bloco_E.sql](scripts/bloco_E.sql)
  - [bloco_F.sql](scripts/bloco_F.sql)
  - [bloco_G.sql](scripts/bloco_G.sql)
  - [bloco_H.sql](scripts/bloco_H.sql)
  - [bloco_I.sql](scripts/bloco_I.sql)
- [README.md](README.md): Documentação do projeto, metodologia, diagnóstico e principais insights.

## Principais insights na exploração

Durante o diagnóstico e mapeamento do banco de dados, foram extraídos alguns insights.

**Tabela de clientes:**
Cada cliente possui um `customer_unique_id` distinto, e pode ter associado um ou mais `customer_id`, pois cada pedido que um cliente realiza gera um `customer_id` único. Além disso, um mesmo cliente pode possuir diferentes `customer_zip_code_prefix`.

**Tabela de geolocalização:**
O `geolocation_zip_code_prefix` não serve como chave primária porque se repete com várias latitudes e longitudes para a mesma cidade (as cidades possuem variações de grafia e acentuação) e possui apenas 5 dígitos. Logo, não possui ligação direta com clientes ou vendedores e possuem registros sem correspondência em ambos os lados.

**Tabela de itens do pedido:**
Há 112.650 linhas, e 98.666 `order_id` distintos, mostrando que um pedido pode ter vários itens (`order_item_id`). Além disso, um pedido pode incluir produtos e vendedores diferentes. O valor total do pedido exige somar o valor dos itens e do frete.

**Tabela de pagamentos:**
Há 103.886 linhas, e 99.440 `order_id` distintos, pois um mesmo pedido pode ter múltiplos registros (`payment_sequential`), e conter diferentes tipos de pagamento e números de parcelas.

**Tabela de avaliações:**
Há 99.224 linhas, e 98.410 `review_id` distintos. Um mesmo pedido pode ter 0 ou várias avaliações, e um mesmo `review_id` pode aparecer em múltiplos pedidos (ligados a diferentes `customer_id` de um mesmo `customer_unique_id`) ou em pedidos com vários (iguais ou diferentes) produtos e vendedores.

**Tabela de pedidos:**
Há 99.441 linhas com `order_id` e `customer_id` únicos (1 para 1 na tabela), funcionando como a tabela central dos pedidos e trazendo datas e status do pedido. Nem todo pedido aparece na tabela de itens de pedido (há pedidos sem itens), e o cruzamento com pagamentos e avaliações mostra casos sem correspondência ou com múltiplas linhas por pedido.

**Tabela de produtos:**
Há 32.951 linhas com `product_id` único, guardando informações de cada produto. Há produtos sem categoria ou com categorias que não constam na tabela de tradução.

**Tabela de vendedores:**
Há 3.095 linhas com `seller_id` único. No recorte da base, todos os vendedores cadastrados aparecem ao menos uma vez nos itens de pedido e cada item de pedido aponta para um único vendedor.

**Tabela de tradução de categorias:**
Possui valores únicos mapeando `product_category_name` (em português) para `product_category_name_english` (em inglês). Toda categoria presente nela aparece em ao menos um produto da base, mas existem categorias nos produtos que não estão cadastradas.

## Principais insights na resolução dos exercícios

Durante a resolução dos exercícios foram extraídos alguns insights.

**Bloco A - Exercício 1:**
Existem pedidos com `order_status = 'delivered'` e `order_delivered_customer_date = ''`. Embora o exercício peça as mais recentes (ordem decrescente), optei por incluir o filtro `ood.order_delivered_customer_date <> ''` para evitar registros com data vazia, o que faria diferença caso a ordenação fosse crescente, onde valores vazios não representam uma data real de entrega.

**Bloco B - Exercício 1:**
Ao usar `INNER JOIN` na tabela de tradução de categorias, itens de produtos sem categoria ou sem tradução ficam de fora. Ao testar com `LEFT JOIN` e comparar a contagem com o total de itens em ambos os casos, fica evidente que há itens vendidos sem categoria traduzida que só aparecem quando o `LEFT JOIN` é usado.

**Bloco B - Exercício 2:**
Nesse exercício comparei a data estimada (`order_estimated_delivery_date`) com a data real de entrega (`order_delivered_customer_date`). Como essas colunas de data são armazenadas como texto (string no padrão YYYY-MM-DD HH:MM:SS) e a data de entrega possui strings vazias (''), adicionei o filtro `ood.order_delivered_customer_date <> ''` para evitar registros vazios na comparação. Já a data estimada não apresentou valores nulos nem strings vazias.

**Bloco B - Exercício 5:**
Nesse exercício, não foi utilizado o `DISTINCT ood.order_id` para identificar os pedidos distintos em que o cliente e o vendedor são do mesmo estado, mas sim, sem o `DISTINCT`, pois há pedidos com mais de um vendedor do mesmo estado. O total de pedidos distintos é de 35.600, e os não distintos 40.756.

**Bloco C - Exercício 4:**
Como `review_score` está associado ao pedido (`order_id`) e não a cada item ou vendedor, fazer `AVG(review_score)` direto após o `JOIN` entre pedidos, itens e avaliações faz com que pedidos com múltiplos itens repitam a mesma nota na média do vendedor. Na prática, isso altera o resultado do `HAVING AVG(...) < 3`: para o vendedor `d71d863e5ef30d94e440c11be17dcd8f`, por exemplo, a consulta direta resulta em 3.24 (ficando de fora), enquanto a pré-agregação por (`seller_id, order_id`) via CTE reduz o peso de pedidos com vários itens e resulta em 2.96 (entrando no filtro).

```sql
WITH nota_pre_agregada AS (
	SELECT
		ooid.seller_id,
		ooid.order_id,
		AVG(oord.review_score) AS avg_review
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	JOIN olist_order_reviews_dataset oord
		ON oord.order_id = ood.order_id
	GROUP BY ooid.seller_id, ooid.order_id
)
SELECT
	npa.seller_id,
	ROUND(AVG(npa.avg_review), 2) AS avg_review
FROM nota_pre_agregada npa
GROUP BY npa.seller_id
HAVING AVG(npa.avg_review) < 3
ORDER BY avg_review DESC;
```

**Bloco C - Exercício 7:**
Ao relacionar itens do pedido, produtos e pagamentos, pedidos com mais de um item ou com múltiplas formas de pagamento geram mais de uma linha para o mesmo pedido antes do `AVG(payment_installments)`. Para a categoria *pc_gamer*, por exemplo, há 10 linhas para 8 pedidos distintos: a média direta sobre as linhas resulta em 2.50 (25/10), enquanto a pré-agregação por (`category, order_id`) via CTE resulta em 2.88 (23/8).

```sql
WITH media_pre_agregada AS (
	SELECT
		COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS category,
		ooid.order_id,
		MAX(oopd.payment_installments) AS num_installments
	FROM olist_order_items_dataset ooid
	JOIN olist_products_dataset opd
		ON opd.product_id = ooid.product_id
	JOIN olist_order_payments_dataset oopd
		ON oopd.order_id = ooid.order_id
	GROUP BY category, ooid.order_id
)
SELECT
	mpa.category,
	ROUND(AVG(mpa.num_installments), 2) AS avg_installments
FROM media_pre_agregada mpa
GROUP BY mpa.category
ORDER BY mpa.category;
```

**Bloco D - Exercício 1:**
Para comparar o gasto total de cada cliente com a média geral por cliente em pedidos entregues (delivered), é preciso agrupar por `customer_unique_id` (e não por `customer_id`, que muda a cada pedido) e calcular a média geral dividindo o total pago por `COUNT(DISTINCT customer_unique_id)`, evitando distorções causadas por múltiplos pedidos ou múltiplas linhas de pagamento.

**Bloco D - Exercício 4:**
Ao comparar o total de frete com o total de itens por pedido, pré-agregar por `order_id` em uma subquery dentro de `EXISTS` organiza melhor a comparação entre as duas somas, evita repetir agregações desnecessárias ao correlacionar com a consulta externa e ajuda a evitar a lentidão de uma subquery correlacionada.

**Bloco F - Exercício 2:**
Ao calcular volume de avaliações e nota média por categoria com `JOIN` direto entre pedidos, itens, produtos e avaliações, `COUNT(DISTINCT oord.review_id)` evita inflar a contagem de avaliações, mas `AVG(oord.review_score)` ainda roda sobre as linhas multiplicadas por múltiplos itens do mesmo pedido, podendo distorcer a nota média da categoria. Logo, evitei usar apenas a CTE abaixo para resolução do exercício:

```sql
WITH volume_nota_avaliacoes AS (
	SELECT
		COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria') AS categoria,
		COUNT(DISTINCT oord.review_id) AS volume,
		ROUND(AVG(oord.review_score), 2) AS nota_media
	FROM olist_orders_dataset ood
	JOIN olist_order_items_dataset ooid
		ON ooid.order_id = ood.order_id
	JOIN olist_products_dataset opd
		ON opd.product_id = ooid.product_id
	JOIN olist_order_reviews_dataset oord
		ON oord.order_id = ood.order_id
	GROUP BY COALESCE(NULLIF(opd.product_category_name, ''), 'sem_categoria')
)
SELECT *
FROM volume_nota_avaliacoes vna
WHERE vna.volume >= 50
ORDER BY
	vna.nota_media ASC,
	vna.volume DESC;
```

**Bloco F - Exercício 3:**
Calcular o frete médio por item e tirar a média simples entre os estados (consulta 1) mede algo diferente de somar o frete por pedido antes da média (consulta 2), além de atribuir o mesmo peso a cada estado independentemente do volume de pedidos.

**Bloco H - Exercício 1:**
Juntar pedidos, itens e avaliações em uma única agregação pode distorcer a nota média (pois há pedidos com vários itens) ou esconder vendedores sem avaliação no período. Separar `faturamento_ticket` da pré-agregação da nota por pedido (`nota_por_pedido` e `nota_por_vendedor`) e usar `LEFT JOIN` mantém as métricas consistentes sem alterar dados.
