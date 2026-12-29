SET NAMES utf8mb4;
-- 6장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.
USE shop;

-- 문제 1. 서브쿼리가 놓인 자리와 이름
-- (가) SELECT 자리: 스칼라 서브쿼리(값 하나)
-- 예측: 1행 / 실제: 1행 (2003, 56962.7059)
SELECT COUNT(*) AS order_count,
       (SELECT AVG(total_amount) FROM orders) AS avg_amount
FROM orders;

-- (나) FROM 자리: 인라인 뷰(표 하나)
-- 예측: 1행 / 실제: 1행 (5)
SELECT COUNT(*) AS category_count
FROM (
    SELECT category
    FROM products
    GROUP BY category
) pc;

-- (다) WHERE 자리: 중첩 서브쿼리(조건)
-- 예측: 1행 / 실제: 1행 (122, 89000)
SELECT product_id,
       price
FROM products
WHERE price = (
    SELECT MAX(price)
    FROM products
);

-- 문제 2. 10월 주문 고객(147명)과 11월 주문 고객(170명)을 이으면?
-- UNION
-- 예측: 1행 / 실제: 1행 (185)
SELECT COUNT(*) AS row_count
FROM (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    UNION
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) mc;

-- UNION ALL(중복을 지우지 않아 주문 370 + 519행이 다 남습니다)
-- 예측: 1행 / 실제: 1행 (889)
SELECT COUNT(*) AS row_count
FROM (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    UNION ALL
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) mc;

-- INTERSECT
-- 예측: 1행 / 실제: 1행 (132)
SELECT COUNT(*) AS row_count
FROM (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    INTERSECT
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) mc;

-- EXCEPT(시험의 Oracle은 MINUS, 8장)
-- 예측: 1행 / 실제: 1행 (15)
SELECT COUNT(*) AS row_count
FROM (
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-10-01'
      AND order_date < '2026-11-01'
    EXCEPT
    SELECT customer_id
    FROM orders
    WHERE order_date >= '2026-11-01'
      AND order_date < '2026-12-01'
) mc;

-- 검산: 10월 147 + 11월 170 = UNION 185 + INTERSECT 132 = 317
-- 예측: 1행 / 실제: 1행 (147, 170)
SELECT COUNT(DISTINCT CASE WHEN order_date < '2026-11-01'
                           THEN customer_id END) AS oct_customers,
       COUNT(DISTINCT CASE WHEN order_date >= '2026-11-01'
                           THEN customer_id END) AS nov_customers
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-12-01';
