SET NAMES utf8mb4;
-- AI 검수: "다음 한 장짜리 주문 대장 표를 제3정규형으로 나눠 줘."
-- 테이블: order_sheet(order_id, order_date, status, customer_id,
-- customer_name, grade, product_id, product_name, category, price,
-- quantity, unit_price)
-- 두 모델 모두 쿼리 없이 표 넷을 냈습니다(원문은 ai_response.md).
-- 표를 만들지 않고(11장) SELECT DISTINCT로 AI 설계를 흉내 냅니다.
USE shop;

-- 1. AI가 정한 주문상품 키 (order_id, product_id)가 겹치는 짝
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
SELECT order_id,
       product_id,
       COUNT(*) AS row_count
FROM order_sheet
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- 2. AI 설계 네 표의 행 수(주문·고객·상품·주문상품)
-- 예측: 1행 / 실제: 1행 (2003, 191, 40, 3467)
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
ai_orders AS (
    SELECT DISTINCT order_id, order_date, status, customer_id
    FROM order_sheet
),
ai_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
    FROM order_sheet
),
ai_products AS (
    SELECT DISTINCT product_id, product_name, category, price
    FROM order_sheet
),
ai_order_items AS (
    SELECT DISTINCT order_id, product_id, quantity, unit_price
    FROM order_sheet
)
SELECT (SELECT COUNT(*) FROM ai_orders) AS order_rows,
       (SELECT COUNT(*) FROM ai_customers) AS customer_rows,
       (SELECT COUNT(*) FROM ai_products) AS product_rows,
       (SELECT COUNT(*) FROM ai_order_items) AS item_rows;

-- 3. 네 표를 다시 잇습니다. 나누기 전과 행 수·합이 같나요?
-- 예측: 1행 / 실제: 1행 (3467, 114090300)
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
ai_orders AS (
    SELECT DISTINCT order_id, order_date, status, customer_id
    FROM order_sheet
),
ai_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
    FROM order_sheet
),
ai_products AS (
    SELECT DISTINCT product_id, product_name, category, price
    FROM order_sheet
),
ai_order_items AS (
    SELECT DISTINCT order_id, product_id, quantity, unit_price
    FROM order_sheet
)
SELECT COUNT(*) AS row_count,
       SUM(aoi.quantity * aoi.unit_price) AS line_sum
FROM ai_order_items aoi
INNER JOIN ai_orders ao ON ao.order_id = aoi.order_id
INNER JOIN ai_customers ac ON ac.customer_id = ao.customer_id
INNER JOIN ai_products ap ON ap.product_id = aoi.product_id;

-- 4. AI가 단 외래 키 orders.customer_id → customers.customer_id
-- 새싹마켓 고객 표(200명)에 없는 번호의 주문(5장의 901~903번)
-- 예측: 0 / 실제: 1행 (8)
SELECT COUNT(*) AS order_count
FROM orders o
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c
    WHERE c.customer_id = o.customer_id
);

-- 5. 한 장 표에서 나눈 고객 표에 주문 없는 고객이 돌아왔을까요?
-- 고객 표 200명 가운데 AI 고객 표에 없는 사람
-- 예측: 0 / 실제: 1행 (12)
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
ai_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
    FROM order_sheet
)
SELECT COUNT(*) AS missing_count
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM ai_customers ac
    WHERE ac.customer_id = c.customer_id
);

-- 6. AI는 price(지금 값)와 unit_price(주문 당시 값)를 따로 뒀습니다.
-- 이 데이터에서 두 값이 다른 줄은?
-- 예측: 여러 줄 / 실제: 1행 (0)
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
SELECT COUNT(*) AS diff_count
FROM order_sheet
WHERE unit_price <> price;
