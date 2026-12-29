SET NAMES utf8mb4;
-- 5절 중간 상태: 제2정규형까지 나눈 세 조각
-- 키 (주문, 상품)의 한쪽에만 종속된 열을 떼어 냈습니다.
USE shop;

-- 세 조각의 행 수
-- 예측: 1행 / 실제: 1행 (2003, 40, 3467)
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
),
split_orders AS (
    SELECT DISTINCT order_id, order_date, status,
           customer_id, customer_name, grade
    FROM order_sheet
),
split_products AS (
    SELECT DISTINCT product_id, product_name, category, price
    FROM order_sheet
),
split_lines AS (
    SELECT DISTINCT order_id, product_id, quantity, unit_price
    FROM order_sheet
)
SELECT (SELECT COUNT(*) FROM split_orders) AS order_rows,
       (SELECT COUNT(*) FROM split_products) AS product_rows,
       (SELECT COUNT(*) FROM split_lines) AS line_rows;

-- 주문 조각에 아직 남은 되풀이: 고객 이름이 주문 수만큼 적힙니다.
-- 고객 번호(키가 아닌 열)가 이름·등급을 정합니다(이행 종속).
-- 예측: 3행 / 실제: 3행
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
),
split_orders AS (
    SELECT DISTINCT order_id, order_date, status,
           customer_id, customer_name, grade
    FROM order_sheet
)
SELECT customer_id,
       customer_name,
       COUNT(*) AS row_count
FROM split_orders
GROUP BY customer_id, customer_name
ORDER BY row_count DESC, customer_id
LIMIT 3;
