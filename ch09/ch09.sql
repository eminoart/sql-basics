SET NAMES utf8mb4;
-- 9장 완성물: 한 장 표를 만들고, ERD를 읽고, 나누어 보기
-- 테이블은 새로 만들지 않아요(CREATE TABLE은 11장). SELECT만 씁니다.
-- 한 장 표는 쿼리마다 맨 앞 WITH order_sheet로 다시 부릅니다.

-- ■ 여는 장면: MD 회의용 한 장 표(주문·고객·상품·주문상품)
USE shop;

-- 고객은 LEFT JOIN으로 이어 고객 표에 없는 번호의 주문도 남깁니다.
-- 예측: 5행 / 실제: 5행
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
       customer_name,
       grade,
       product_name
FROM order_sheet
ORDER BY order_id, product_id
LIMIT 5;

-- 행 수 검산: 주문상품 3,467행과 같으면 빠진 줄이 없습니다.
-- 예측: 3467 / 실제: 1행 (3467)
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
SELECT COUNT(*) AS row_count
FROM order_sheet;

-- 지안: "그 표, 고객이 몇 명이에요?" 고객 표 200명 가운데
-- 한 장 표에 한 줄이라도 있는 사람을 셉니다.
-- 예측: 200 / 실제: 1행 (188)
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
SELECT COUNT(*) AS customer_count
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM order_sheet s
    WHERE s.customer_id = c.customer_id
);

-- 한 장 표에 없는 고객: 주문이 없으면 적을 줄이 없습니다.
-- 예측: 12행 / 실제: 12행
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
SELECT customer_id,
       name,
       grade,
       join_date
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM order_sheet s
    WHERE s.customer_id = c.customer_id
)
ORDER BY customer_id;

-- 같은 상품 정보가 몇 줄에 되풀이될까요? 가격을 바꾸면 고칠 곳 수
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
)
SELECT product_id,
       product_name,
       price,
       COUNT(*) AS row_count
FROM order_sheet
GROUP BY product_id, product_name, price
ORDER BY row_count DESC
LIMIT 3;

-- 회의엔 완료 주문만 두자며 취소·환불 줄을 지우면 누가 사라질까요?
-- 완료 줄이 하나도 없는 고객을 찾습니다(지우는 DELETE는 11장).
-- 예측: 0행 / 실제: 1행 (165, 한서수, 일반, 환불, 2026-07-07)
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
SELECT customer_id,
       customer_name,
       grade,
       status,
       order_date
FROM order_sheet s
WHERE NOT EXISTS (
    SELECT 1
    FROM order_sheet d
    WHERE d.customer_id = s.customer_id
      AND d.status = '완료'
);

-- ■ 2절 엔터티와 속성: orders 엔터티의 인스턴스(행) 수
-- 예측: 1행 / 실제: 1행 (2003)
SELECT COUNT(*) AS instance_count
FROM orders;

-- 속성(열) 수는 information_schema(0장)의 columns 표에서 셉니다.
-- 열 이름이 대문자로 나와서 AS로 소문자 이름을 붙였습니다.
-- 예측: 4행 / 실제: 4행
SELECT table_name AS table_name,
       COUNT(*) AS column_count
FROM information_schema.columns
WHERE table_schema = 'shop'
GROUP BY table_name
ORDER BY table_name;

-- ■ 3절 관계: ERD가 없을 때 관계 목록을 뽑습니다(외래 키 목록).
-- 네 회사 DB에서 부모 표를 가리키는 열
-- 예측: 13행 / 실제: 13행
SELECT table_schema AS db_name,
       table_name AS child_table,
       column_name AS fk_column,
       referenced_table_name AS parent_table
FROM information_schema.key_column_usage
WHERE table_schema IN ('shop', 'bank', 'game', 'civic')
  AND referenced_table_name IS NOT NULL
ORDER BY db_name, child_table, fk_column;

-- 선택성: 고객 한 명의 주문 수. 가장 적으면 0건일까요?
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

-- 주문 한 건의 주문상품 수. 0건인 주문이 있을까요?
-- 예측: 1행 / 실제: 1행 (1, 5)
SELECT MIN(line_count) AS min_lines,
       MAX(line_count) AS max_lines
FROM (
    SELECT o.order_id,
           COUNT(oi.order_item_id) AS line_count
    FROM orders o
    LEFT JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY o.order_id
) ol;

-- ■ 4절 식별자: 네 회사 DB의 기본 키(주식별자가 테이블에서 된 것)
-- 예측: 17행 / 실제: 17행
SELECT table_schema AS db_name,
       table_name AS table_name,
       column_name AS pk_column,
       ordinal_position AS key_order
FROM information_schema.key_column_usage
WHERE table_schema IN ('shop', 'bank', 'game', 'civic')
  AND constraint_name = 'PRIMARY'
ORDER BY db_name, table_name, key_order;

USE civic;

-- 복합 식별자: 같은 동·같은 해가 두 줄인 곳(있으면 식별자가 못 됩니다)
-- 예측: 0행 / 실제: 0행
SELECT region_id,
       year,
       COUNT(*) AS row_count
FROM population
GROUP BY region_id, year
HAVING COUNT(*) > 1;

-- 동 번호 하나만으로는? 행 수와 서로 다른 동 수를 견줍니다.
-- 예측: 1행 / 실제: 1행 (120, 24)
SELECT COUNT(*) AS row_count,
       COUNT(DISTINCT region_id) AS region_count
FROM population;

USE shop;

-- 인조식별자 order_item_id 말고 (주문, 상품) 짝도 행을 가려낼까요?
-- 예측: 0행 / 실제: 0행
SELECT order_id,
       product_id,
       COUNT(*) AS row_count
FROM order_items
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- ■ 5절 정규화: 한 장 표의 식별자 후보 (주문, 상품) 짝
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

-- 함수 종속: 고객 번호 하나에 이름이나 등급이 둘 이상인 번호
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
SELECT customer_id
FROM order_sheet
GROUP BY customer_id
HAVING COUNT(DISTINCT customer_name) > 1
    OR COUNT(DISTINCT grade) > 1;

-- 거꾸로: 이름 하나에 고객 번호가 둘 이상인 이름
-- 예측: 0행 / 실제: 4행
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
SELECT customer_name,
       COUNT(DISTINCT customer_id) AS id_count
FROM order_sheet
WHERE customer_name IS NOT NULL
GROUP BY customer_name
HAVING COUNT(DISTINCT customer_id) > 1
ORDER BY customer_name;

-- 상품 번호 하나에 이름·분류·가격이 둘 이상인 번호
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
HAVING COUNT(DISTINCT product_name) > 1
    OR COUNT(DISTINCT category) > 1
    OR COUNT(DISTINCT price) > 1;

-- 주문 번호 하나에 날짜·상태·고객이 둘 이상인 번호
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
HAVING COUNT(DISTINCT order_date) > 1
    OR COUNT(DISTINCT status) > 1
    OR COUNT(DISTINCT customer_id) > 1;

-- 주문 당시 단가도 상품 번호 하나에 하나뿐일까요?
-- 예측: 여러 행 / 실제: 0행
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
HAVING COUNT(DISTINCT unit_price) > 1;

-- 지금 가격과 주문 당시 단가가 다른 줄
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

-- 나누기 전 한 장 표의 행 수와 금액 합(검산 기준)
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
)
SELECT COUNT(*) AS row_count,
       SUM(quantity * unit_price) AS line_sum
FROM order_sheet;

-- 제3정규형으로 나눈 네 조각의 행 수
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
split_orders AS (
    SELECT DISTINCT order_id, order_date, status, customer_id
    FROM order_sheet
),
split_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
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
       (SELECT COUNT(*) FROM split_customers) AS customer_rows,
       (SELECT COUNT(*) FROM split_products) AS product_rows,
       (SELECT COUNT(*) FROM split_lines) AS line_rows;

-- 나눈 고객 조각 191행 가운데 이름이 없는 번호(고객 표에 없음)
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
split_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
    FROM order_sheet
)
SELECT customer_id,
       customer_name,
       grade
FROM split_customers
WHERE customer_name IS NULL
ORDER BY customer_id;

-- 나눈 네 조각을 다시 잇습니다. 행 수와 합이 나누기 전과 같나요?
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
split_orders AS (
    SELECT DISTINCT order_id, order_date, status, customer_id
    FROM order_sheet
),
split_customers AS (
    SELECT DISTINCT customer_id, customer_name, grade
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
SELECT COUNT(*) AS row_count,
       SUM(sl.quantity * sl.unit_price) AS line_sum
FROM split_lines sl
INNER JOIN split_orders so ON so.order_id = sl.order_id
INNER JOIN split_customers sc ON sc.customer_id = so.customer_id
INNER JOIN split_products sp ON sp.product_id = sl.product_id;

-- 잘못 나눈 예: 고객 번호 대신 이름으로 나누고 이름으로 이으면
-- 주문 2,003건이 몇 건이 될까요?
-- 예측: 2003 / 실제: 1행 (2114)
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
orders_by_name AS (
    SELECT DISTINCT order_id, customer_name
    FROM order_sheet
),
customers_by_name AS (
    SELECT DISTINCT customer_name, customer_id, grade
    FROM order_sheet
)
SELECT COUNT(*) AS row_count
FROM orders_by_name obn
LEFT JOIN customers_by_name cbn
  ON cbn.customer_name = obn.customer_name;

-- 반정규화 꼴: total_amount는 주문상품 합을 미리 적어 둔 값입니다.
-- 두 곳의 값이 어긋난 주문(6장에서 찾은 5건)
-- 예측: 0행 / 실제: 5행
SELECT o.order_id,
       o.total_amount,
       SUM(oi.quantity * oi.unit_price) AS line_sum
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> SUM(oi.quantity * oi.unit_price)
ORDER BY o.order_id;

-- ■ 6절 모델이 표현하는 트랜잭션: 이체 한 번은 두 줄입니다.
USE bank;

-- 첫 이체(transfer_id 1)의 두 줄
-- 예측: 2행 / 실제: 2행
SELECT txn_id,
       account_id,
       txn_type,
       amount,
       transfer_id
FROM transactions
WHERE transfer_id = 1
ORDER BY txn_id;

-- 두 줄이 아닌 이체 번호(한 줄만 들어가면 돈이 사라집니다)
-- 예측: 0행 / 실제: 0행
SELECT transfer_id,
       COUNT(*) AS row_count
FROM transactions
WHERE transfer_id IS NOT NULL
GROUP BY transfer_id
HAVING COUNT(*) <> 2;

-- Null 속성: 값이 없을 수 있는 열(2장). 계좌 수와 값이 있는 수
-- 예측: 1행 / 실제: 1행 (536, 194, 29)
SELECT COUNT(*) AS account_count,
       COUNT(interest_rate) AS rate_count,
       COUNT(closed_date) AS closed_count
FROM accounts;

-- 10장 예고: 푸른시 시-구-동(regions의 parent_id)을 한 번에 펼칩니다.
