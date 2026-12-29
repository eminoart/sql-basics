SET NAMES utf8mb4;
-- 6장 자주 하는 실수: 3·4번은 오류, 1·2번은 오류 없이 틀립니다.
USE civic;

-- 1. [오류 없이 틀림] NOT IN 안쪽에 NULL. 가장 아래 단계(동)를 찾으려
-- 했는데, 시의 parent_id NULL이 안쪽 결과에 섞입니다.
-- 예측: 24 / 실제: 1행 (0)
SELECT COUNT(*) AS region_count
FROM regions
WHERE region_id NOT IN (
    SELECT parent_id
    FROM regions
);

-- 고치기: 안쪽에서 NULL을 뺍니다. 동 24곳이 나옵니다.
-- 예측: 24 / 실제: 1행 (24)
SELECT COUNT(*) AS region_count
FROM regions
WHERE region_id NOT IN (
    SELECT parent_id
    FROM regions
    WHERE parent_id IS NOT NULL
);

USE shop;

-- 2. [오류 없이 틀림] UNION으로 이은 뒤 더함. 금액이 같은 주문이 한
-- 줄로 줄어듭니다. 10월 18808800 + 11월 25572400 = 44381200이어야 합니다.
-- 예측: 44381200 / 실제: 1행 (25938100)
SELECT SUM(total_amount) AS total_sales
FROM (
    SELECT total_amount
    FROM orders
    WHERE status = '완료'
      AND order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    UNION
    SELECT total_amount
    FROM orders
    WHERE status = '완료'
      AND order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) tm;

-- 고치기: UNION ALL로 잇습니다. 주문 328 + 464 = 792행이 다 남습니다.
-- 예측: 44381200 / 실제: 1행 (44381200, 792)
SELECT SUM(total_amount) AS total_sales,
       COUNT(*) AS order_count
FROM (
    SELECT total_amount
    FROM orders
    WHERE status = '완료'
      AND order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    UNION ALL
    SELECT total_amount
    FROM orders
    WHERE status = '완료'
      AND order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) tm;

-- 3. [오류] 값 하나를 기대한 자리(=)에 여러 행.
-- 11월 11일에 주문한 고객 번호는 한 명이 아닙니다.
-- 예측: 1행 / 결과: 오류 1242
SELECT name
FROM customers
WHERE customer_id = (
    SELECT customer_id
    FROM orders
    WHERE order_date = '2026-11-11'
);

-- 고치기: 여러 값과 비교하는 IN으로
-- 예측: 34행 / 실제: 34행
SELECT name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE order_date = '2026-11-11'
);

-- 4. [오류] 인라인 뷰에 별칭을 붙이지 않음. MySQL은 꼭 붙여야 합니다.
-- 예측: 1행 / 결과: 오류 1248
SELECT COUNT(*) AS row_count
FROM (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
);

-- 고치기: 닫는 괄호 뒤에 별칭(ol)
-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS row_count
FROM (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
) ol;
