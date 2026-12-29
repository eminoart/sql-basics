SET NAMES utf8mb4;
-- 7장 완성물: 윈도우 함수(OVER), 순위 함수와 동점, 그룹별 Top-N,
-- 누적과 LAG, 별빛농장 레벨별 상위 3명
-- 쿼리마다 '예측 / 실제'를 적습니다. 예측은 실행 전에 적습니다.

-- ■ 여는 장면: 레벨별 1등의 경험치. 그런데 1등이 누구죠?
USE game;

-- 예측: 레벨마다 한 줄 / 실제: 25행
SELECT level,
       MAX(exp) AS max_exp
FROM players
GROUP BY level
ORDER BY level;

-- ■ 1절 GROUP BY와 OVER, 나란히
USE shop;

-- 같은 분류 평균 가격을 GROUP BY와 OVER로 구합니다.
-- GROUP BY: 분류마다 한 줄로 접힙니다.
-- 예측: 5행 / 실제: 5행
SELECT category,
       AVG(price) AS category_avg
FROM products
GROUP BY category
ORDER BY category;

-- OVER: 상품 행은 그대로 두고 옆에 분류 평균을 붙입니다.
-- 예측: ?행 / 실제: 40행
SELECT product_name,
       category,
       price,
       AVG(price) OVER (PARTITION BY category) AS category_avg
FROM products
ORDER BY category, price DESC;

-- OVER ()처럼 괄호가 비면 표 전체가 한 묶음입니다.
-- 예측: 40행 / 실제: 40행
SELECT product_name,
       price,
       AVG(price) OVER () AS all_avg
FROM products
ORDER BY price DESC;

-- ■ 2절 순위 함수와 동점: 비싼 상품부터 번호 셋
-- 39900원과 34900원이 두 개씩입니다.
-- 예측: 10행 / 실제: 10행
SELECT product_id,
       price,
       ROW_NUMBER() OVER (ORDER BY price DESC) AS row_no,
       RANK() OVER (ORDER BY price DESC) AS rank_no,
       DENSE_RANK() OVER (ORDER BY price DESC) AS dense_no
FROM products
ORDER BY price DESC, product_id
LIMIT 10;

-- ■ 3절 그룹별 Top-N: 분류별 매출 상위 3개 상품

-- 이 단계만 실행: 상품별 완료 매출(주문상품 기준, 5장)
-- 예측: 40행 / 실제: 1행 (40, 104066200)
WITH product_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM order_items oi
    INNER JOIN orders o ON o.order_id = oi.order_id
    INNER JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = '완료'
    GROUP BY p.category, p.product_name
)
SELECT COUNT(*) AS row_count,
       SUM(total_sales) AS total_sales
FROM product_sales;

-- 순위를 WHERE에서 바로 거르면 오류입니다.
-- 예측: 15행 / 결과: 오류 3593
WITH product_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM order_items oi
    INNER JOIN orders o ON o.order_id = oi.order_id
    INNER JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = '완료'
    GROUP BY p.category, p.product_name
)
SELECT category,
       product_name,
       total_sales
FROM product_sales
WHERE RANK() OVER (PARTITION BY category
                   ORDER BY total_sales DESC) <= 3;

-- 순위를 붙이는 단계를 하나 더 두고, 바깥에서 거릅니다.
-- 예측: 15행 / 실제: 15행
WITH product_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM order_items oi
    INNER JOIN orders o ON o.order_id = oi.order_id
    INNER JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = '완료'
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT category,
           product_name,
           total_sales,
           RANK() OVER (PARTITION BY category
                        ORDER BY total_sales DESC) AS sales_rank
    FROM product_sales
)
SELECT category,
       product_name,
       total_sales,
       sales_rank
FROM ranked
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- ■ 4절 누적과 LAG: 월별 완료 매출, 누적, 전월 대비
-- 검산: 마지막 달의 누적 = 완료 매출 104072200
-- 예측: 5행 / 실제: 5행
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
           SUM(total_amount) AS total_sales
    FROM orders
    WHERE status = '완료'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT order_month,
       total_sales,
       SUM(total_sales) OVER (ORDER BY order_month) AS running_sales,
       total_sales - LAG(total_sales) OVER (ORDER BY order_month)
         AS sales_change
FROM monthly
ORDER BY order_month;

-- ■ 5절 별빛농장: 레벨별 경험치 상위 3명(중간 단계는 _steps/)
USE game;

-- 완성: RANK는 3위가 여럿이면 모두 3위로 남깁니다.
-- 예측: 67행보다 많음 / 실제: 71행
WITH ranked AS (
    SELECT level,
           player_id,
           exp,
           RANK() OVER (PARTITION BY level
                        ORDER BY exp DESC) AS rank_no
    FROM players
)
SELECT level,
       player_id,
       exp,
       rank_no
FROM ranked
WHERE rank_no <= 3
ORDER BY level, rank_no, player_id;

-- 검산: 세 함수로 자르면 각각 몇 명?
-- 예측: 1행 / 실제: 1행 (67, 71, 80)
WITH ranked AS (
    SELECT level,
           ROW_NUMBER() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS row_no,
           RANK() OVER (PARTITION BY level
                        ORDER BY exp DESC) AS rank_no,
           DENSE_RANK() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS dense_no
    FROM players
)
SELECT SUM(CASE WHEN row_no <= 3 THEN 1 ELSE 0 END) AS by_row_number,
       SUM(CASE WHEN rank_no <= 3 THEN 1 ELSE 0 END) AS by_rank,
       SUM(CASE WHEN dense_no <= 3 THEN 1 ELSE 0 END) AS by_dense_rank
FROM ranked;

-- 플레이어가 3명이 안 되는 레벨
-- 예측: 몇 곳 / 실제: 6행
SELECT level,
       COUNT(*) AS player_count
FROM players
GROUP BY level
HAVING COUNT(*) < 3
ORDER BY level;
