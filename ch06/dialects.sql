SET NAMES utf8mb4;
-- 6장 한 쿼리, 두 방언: MySQL 쪽
-- Oracle 쪽은 주석으로만 적었어요(Oracle 실행은 8장에서 해요).
USE shop;

-- 빼기: MySQL은 EXCEPT(8.0.31부터)만 알아요. MINUS는 오류예요.
-- Oracle은 MINUS, 21c부터 EXCEPT도 같은 뜻이에요.
-- 예측: 15행 / 결과: 오류 1064
SELECT customer_id
FROM orders
WHERE order_date >= '2026-10-01'
  AND order_date < '2026-11-01'
MINUS
SELECT customer_id
FROM orders
WHERE order_date >= '2026-11-01'
  AND order_date < '2026-12-01';

-- 인라인 뷰 별칭: MySQL은 꼭 붙이고(없으면 1248) AS도 돼요. Oracle은
-- 없어도 되고 AS를 쓰면 오류(ORA-03048). 책은 AS 없이 써요.
-- 예측: 2003 / 실제: 1행 (2003)
SELECT COUNT(*) AS row_count
FROM (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
) AS ol;

-- WITH: 두 방언 모두 써요(MySQL은 8.0부터). 자기 자신을 부르는 WITH는
-- MySQL은 WITH RECURSIVE, Oracle은 WITH만 써요(10장).
-- 예측: 1행 / 실제: 1행 (2003)
WITH order_lines AS (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
)
SELECT COUNT(*) AS row_count
FROM order_lines;
