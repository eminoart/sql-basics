SET NAMES utf8mb4;
-- 6장 내 직무로 풀기: 쇼핑(새싹마켓)
USE shop;

-- 문제 1. 평균 가격보다 비싼 상품
-- 안쪽만: 평균 가격
-- 예측: 1행 / 실제: 1행 (25715.0000)
SELECT AVG(price) AS avg_price
FROM products;

-- 예측: 40개의 절반쯤 / 실제: 13행
SELECT product_name,
       category,
       price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;

-- 문제 2. 주문 금액과 주문상품 합계가 안 맞는 주문
-- 5장의 6,000원 차이(104072200 - 104066200)를 찾습니다.
-- 예측: 5행 / 실제: 5행
SELECT o.order_id,
       o.status,
       o.total_amount,
       ol.item_sum
FROM orders o
INNER JOIN (
    SELECT order_id,
           SUM(quantity * unit_price) AS item_sum
    FROM order_items
    GROUP BY order_id
) ol ON ol.order_id = o.order_id
WHERE o.total_amount <> ol.item_sum
ORDER BY o.order_id;

-- 검산: 다섯 주문의 차이를 더하면 6000
-- 예측: 6000 / 실제: 1행 (5, 6000)
SELECT COUNT(*) AS order_count,
       SUM(o.total_amount - ol.item_sum) AS diff_sum
FROM orders o
INNER JOIN (
    SELECT order_id,
           SUM(quantity * unit_price) AS item_sum
    FROM order_items
    GROUP BY order_id
) ol ON ol.order_id = o.order_id
WHERE o.total_amount <> ol.item_sum;
