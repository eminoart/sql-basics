SET NAMES utf8mb4;
-- 9장 SQLD 맛보기 확인용: 실행해서 보기를 맞춰 봅니다.
-- 1과목은 개념 문제라 데이터로 확인할 수 있는 보기만 실행합니다.
USE shop;

-- 9-01. 엔터티 orders의 인스턴스 수와 속성 수
-- 인스턴스(행)
-- 예측: 1행 / 실제: 1행 (2003)
SELECT COUNT(*) AS instance_count
FROM orders;

-- 속성(열)
-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(*) AS attribute_count
FROM information_schema.columns
WHERE table_schema = 'shop'
  AND table_name = 'orders';

-- 9-02. order_items의 기본 키 열(order_id가 들어 있나요?)
-- 예측: 1행 / 실제: 1행 (order_item_id)
SELECT column_name AS pk_column
FROM information_schema.key_column_usage
WHERE table_schema = 'shop'
  AND table_name = 'order_items'
  AND constraint_name = 'PRIMARY';

-- (order_id, product_id) 짝이 겹치는 곳(없으면 보조식별자 후보)
-- 예측: 0행 / 실제: 0행
SELECT order_id,
       product_id,
       COUNT(*) AS row_count
FROM order_items
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- 9-03. 표 (order_id, product_id, order_date, product_name,
-- quantity)의 종속: 주문 번호 → 주문일, 상품 번호 → 상품 이름
-- 키의 한쪽에만 종속된 열이 있으면 제2정규형이 아닙니다.
-- 예측: 0행 / 실제: 0행
WITH order_sheet AS (
    SELECT o.order_id,
           o.order_date,
           o.status,
           o.customer_id,
           c.name AS customer_name,
           c.grade,
           oi.product_id,
           p.product_name,
           p.category,
           p.price,
           oi.quantity,
           oi.unit_price
    FROM orders o
    LEFT JOIN customers c ON c.customer_id = o.customer_id
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN products p ON p.product_id = oi.product_id
)
SELECT order_id
FROM order_sheet
GROUP BY order_id
HAVING COUNT(DISTINCT order_date) > 1;

-- 예측: 0행 / 실제: 0행
WITH order_sheet AS (
    SELECT o.order_id,
           o.order_date,
           o.status,
           o.customer_id,
           c.name AS customer_name,
           c.grade,
           oi.product_id,
           p.product_name,
           p.category,
           p.price,
           oi.quantity,
           oi.unit_price
    FROM orders o
    LEFT JOIN customers c ON c.customer_id = o.customer_id
    INNER JOIN order_items oi ON oi.order_id = o.order_id
    INNER JOIN products p ON p.product_id = oi.product_id
)
SELECT product_id
FROM order_sheet
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1;

-- 9-04. 관계 읽기: 고객 한 명의 주문 수(가장 적은 값·많은 값)
-- 예측: 1행 / 실제: 1행 (0, 40)
SELECT MIN(order_count) AS min_orders,
       MAX(order_count) AS max_orders
FROM (
    SELECT c.customer_id,
           COUNT(o.order_id) AS order_count
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    GROUP BY c.customer_id
) co;

-- 주문 한 건에 담긴 상품 수(가장 많은 값)
-- 예측: 1행 / 실제: 1행 (5)
SELECT MAX(product_count) AS max_products
FROM (
    SELECT order_id,
           COUNT(DISTINCT product_id) AS product_count
    FROM order_items
    GROUP BY order_id
) op;

-- 상품 하나가 담긴 주문 수(가장 많은 값)
-- 둘 다 1보다 크면 주문과 상품은 N:M입니다.
-- 예측: 1행 / 실제: 1행 (162)
SELECT MAX(order_count) AS max_orders
FROM (
    SELECT product_id,
           COUNT(DISTINCT order_id) AS order_count
    FROM order_items
    GROUP BY product_id
) po;
