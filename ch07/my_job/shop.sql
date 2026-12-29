SET NAMES utf8mb4;
-- 7장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 고객별 첫 완료 주문
-- 같은 날 두 건이면 주문 번호가 작은 쪽을 첫 주문으로 봅니다.
-- 고객 번호는 주문 표 기준(고객 표에 없는 901~903 포함, 6장 190명).
-- 예측: 190행 / 실제: 190행
WITH numbered AS (
    SELECT customer_id,
           order_id,
           order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id
                              ORDER BY order_date, order_id)
             AS order_no
    FROM orders
    WHERE status = '완료'
)
SELECT customer_id,
       order_id,
       order_date
FROM numbered
WHERE order_no = 1
ORDER BY customer_id;

-- 문제 2. 분류마다 두 번째로 비싼 상품
-- 같은 가격이 있으면 함께 두 번째로 보도록 DENSE_RANK를 씁니다.
-- 예측: 5행 / 실제: 5행
WITH ranked AS (
    SELECT category,
           product_name,
           price,
           DENSE_RANK() OVER (PARTITION BY category
                              ORDER BY price DESC) AS price_rank
    FROM products
)
SELECT category,
       product_name,
       price
FROM ranked
WHERE price_rank = 2
ORDER BY category;
