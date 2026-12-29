SET NAMES utf8mb4;
-- 12장 실전 1회분: exam_check.sql을 MySQL 8.4로 옮겨 실행(검증용)
-- 해설의 'MySQL에서는' 메모 근거. 작은 판 세 개를 따로 넣은 DB
-- ch12_shop·ch12_bank·ch12_civic에서 돌린다(check_ch12.sh가 만든다).
-- Oracle에만 있는 문법(CUBE, FETCH FIRST, CONNECT BY, PIVOT,
-- UNPIVOT, REGEXP_COUNT, MERGE, FULL OUTER JOIN)은 옮기지 않았다.
-- 문항 번호는 exam_check.sql의 ■ 표시와 같다.

-- ■ 12-09 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (2.5000, 1.2500, 1.2500)
WITH rates (account_no, interest_rate) AS (
    SELECT 'A', 3 UNION ALL
    SELECT 'B', NULL UNION ALL
    SELECT 'C', 2 UNION ALL
    SELECT 'D', NULL
)
SELECT AVG(interest_rate) AS avg_rate,
       AVG(IFNULL(interest_rate, 0)) AS avg_nvl,
       SUM(interest_rate) / COUNT(*) AS sum_div_all
FROM rates;

-- ■ 12-12 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (4, 2)
WITH logins (player_id, device) AS (
    SELECT 7, '폰' UNION ALL
    SELECT 7, '폰' UNION ALL
    SELECT 7, NULL UNION ALL
    SELECT 7, NULL UNION ALL
    SELECT 9, '태블릿' UNION ALL
    SELECT 9, '폰'
)
SELECT (SELECT COUNT(*)
        FROM (SELECT DISTINCT player_id, device FROM logins) d)
           AS distinct_rows,
       COUNT(DISTINCT device) AS device_kinds
FROM logins;

-- ■ 12-13 MySQL: WHERE에 SELECT 별칭은 MySQL도 오류
USE ch12_shop;

-- 결과: 오류 1054
SELECT price * 2 AS double_price
FROM products
WHERE double_price > 50000;

-- ■ 12-14 MySQL: ''는 값이라 길이 0, ||는 OR라 NULL(0 OR NULL)
-- 예측: 1행 / 실제: 1행 (농장, 2, NULL, 0)
SELECT SUBSTRING('별빛농장-2026', 3, 2) AS r1,
       CHAR_LENGTH(TRIM('  씨앗  ')) AS r2,
       '씨앗' || NULL AS r3,
       CHAR_LENGTH('') AS r4;

-- ■ 12-15 MySQL: ROUND(-2.5)도 -3
-- 예측: 1행 / 실제: 1행 (-3, -2, -2, -3)
SELECT ROUND(-2.5) AS r1,
       TRUNCATE(-2.5, 0) AS r2,
       CEIL(-2.5) AS r3,
       FLOOR(-2.5) AS r4;

-- ■ 12-16 MySQL: DATEDIFF·DATE_ADD로 같은 값
USE ch12_bank;

-- 예측: 1행 / 실제: 1행 (155, 2025-07-10, 01:00)
SELECT DATEDIFF(closed_date, opened_date) AS days_open,
       DATE_FORMAT(DATE_ADD(opened_date, INTERVAL 7 DAY), '%Y-%m-%d')
           AS week_later,
       DATE_FORMAT(DATE_ADD(opened_date, INTERVAL 1 HOUR), '%H:%i')
           AS hour_later
FROM accounts
WHERE account_id = 10078;

USE ch12_shop;

-- ■ 12-17 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (23, 14)
SELECT COUNT(NULLIF(grade, '실버')) AS not_silver,
       SUM(CASE WHEN IFNULL(grade, '일반') = '일반'
                THEN 1 ELSE 0 END) AS basic_count
FROM customers;

-- ■ 12-18 MySQL: 같은 결과(GROUP BY에 별칭도 됩니다)
-- 예측: 2행 / 실제: 2행
SELECT CASE WHEN price >= 30000 THEN '중'
            WHEN price >= 50000 THEN '고'
            ELSE '저'
       END AS price_band,
       COUNT(*) AS product_count
FROM products
GROUP BY price_band
ORDER BY price_band;

-- ■ 12-19 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (6, 0)
SELECT SUM(coupon_code <> 'WELCOME10') AS not_welcome,
       COUNT(CASE WHEN coupon_code NOT IN ('WELCOME10', NULL)
                  THEN 1 END) AS not_in_null
FROM orders;

-- ■ 12-20 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (3, 4)
WITH codes (code) AS (
    SELECT 'NOV11' UNION ALL
    SELECT 'NOV_11' UNION ALL
    SELECT 'NOVX11' UNION ALL
    SELECT 'NOV1' UNION ALL
    SELECT 'N0V11'
)
SELECT SUM(code LIKE 'NOV_1%') AS underscore,
       SUM(code LIKE 'NOV%1') AS percent_one
FROM codes;

-- ■ 12-21 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (10)
SELECT COUNT(*) AS row_count
FROM products
WHERE category = '도서'
   OR category = '식품'
  AND price >= 20000;

-- ■ 12-22 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (경기, 2)
WITH members (customer_id, city, grade) AS (
    SELECT 1, '경기', '실버' UNION ALL
    SELECT 2, '경기', 'VIP' UNION ALL
    SELECT 3, '경기', '일반' UNION ALL
    SELECT 4, '서울', '골드' UNION ALL
    SELECT 5, '서울', NULL UNION ALL
    SELECT 6, '서울', '일반'
)
SELECT city,
       COUNT(*) AS member_count
FROM members
WHERE grade <> '일반'
GROUP BY city
HAVING COUNT(*) >= 2
ORDER BY city;

-- ■ 12-23 MySQL: 집계 함수 안 집계는 둘 다 오류
-- 결과: 오류 1111
SELECT MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;

-- 예측: 1행 / 실제: 1행 (40)
SELECT COUNT(*) AS product_count
FROM products
HAVING COUNT(*) > 10;

-- 결과: 오류 1111
SELECT category, MAX(AVG(price)) AS max_avg_price
FROM products
GROUP BY category;

-- ■ 12-24 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (0, NULL)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품';

-- 예측: 0행 / 실제: 0행
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sum
FROM orders
WHERE status = '반품'
GROUP BY status;

-- ■ 12-25 MySQL: 내림차순에서 NULL이 맨 뒤라 결과가 다릅니다
USE ch12_bank;

-- 예측: 3행 / 실제: 3행
SELECT account_id, interest_rate
FROM accounts
ORDER BY interest_rate DESC, account_id
LIMIT 3;

-- 첫 행만 확인
-- 예측: 1행 / 실제: 1행 (10004, 3.10)
SELECT account_id, interest_rate
FROM accounts
ORDER BY interest_rate DESC, account_id
LIMIT 1;

-- ■ 12-26 MySQL: 같은 오류(번호만 다름)
USE ch12_shop;

-- 결과: 오류 1055
SELECT category, COUNT(*)
FROM products
GROUP BY category
ORDER BY price;

-- ■ 12-27 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (39)
WITH bands (band, low_price, high_price) AS (
    SELECT '저', 0, 19999 UNION ALL
    SELECT '중', 20000, 39999 UNION ALL
    SELECT '고', 40000, 59999
)
SELECT COUNT(*) AS row_count
FROM products p
INNER JOIN bands b
        ON p.price BETWEEN b.low_price AND b.high_price;

-- ■ 12-28 MySQL: 같은 결과
-- 예측: 1행 / 실제: 1행 (4, 516800)
SELECT COUNT(*) AS row_count,
       SUM(o.total_amount) AS amount_sum
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_id = 10021;

-- ■ 12-29 MySQL: (가)는 같음, FULL OUTER JOIN은 없습니다
USE ch12_bank;

-- 예측: 1행 / 실제: 1행 (8)
SELECT COUNT(*) AS row_count
FROM branches b
LEFT OUTER JOIN accounts a
             ON a.branch_id = b.branch_id
            AND a.product_type = '예금';

-- ■ 12-30 MySQL: CROSS JOIN … ON이 오류 없이 INNER JOIN처럼 실행됩니다
-- 예측: 14행 / 실제: 14행
SELECT b.branch_name, a.account_id
FROM branches b
CROSS JOIN accounts a ON a.branch_id = b.branch_id;

-- ■ 12-31 MySQL: 같은 결과(작은 표라 DB와 상관없음)
-- 예측: 1행 / 실제: 1행 (2, 3)
WITH items (item_name, category, price) AS (
    SELECT '당근 씨앗', '씨앗', 100 UNION ALL
    SELECT '감자 씨앗', '씨앗', 300 UNION ALL
    SELECT '기본 비료', '비료', 1000 UNION ALL
    SELECT '고급 비료', '비료', 2000 UNION ALL
    SELECT '특급 비료', '비료', 3000 UNION ALL
    SELECT '황금 물뿌리개', '도구', 5000
)
SELECT (SELECT COUNT(*)
        FROM items i
        WHERE i.price > (SELECT AVG(s.price)
                         FROM items s
                         WHERE s.category = i.category))
           AS by_category,
       (SELECT COUNT(*)
        FROM items i
        WHERE i.price > (SELECT AVG(s.price) FROM items s))
           AS by_all;

-- ■ 12-32 MySQL: 같은 오류(번호만 다름)
USE ch12_shop;

-- 결과: 오류 1242
SELECT product_name
FROM products
WHERE price = (SELECT MAX(price)
               FROM products
               GROUP BY category);

-- ■ 12-33 MySQL: MINUS 대신 EXCEPT, 결과는 같음
-- 예측: 1행 / 실제: 1행 (2, 2, 8)
WITH oct (coupon_code) AS (
    SELECT 'WELCOME10' UNION ALL
    SELECT 'WELCOME10' UNION ALL
    SELECT 'FALL2026' UNION ALL
    SELECT NULL UNION ALL
    SELECT 'VIPONLY'
),
nov (coupon_code) AS (
    SELECT 'FALL2026' UNION ALL
    SELECT NULL UNION ALL
    SELECT 'NOV11'
)
SELECT (SELECT COUNT(*) FROM (SELECT coupon_code FROM oct
                              EXCEPT
                              SELECT coupon_code FROM nov) e)
           AS except_rows,
       (SELECT COUNT(*) FROM (SELECT coupon_code FROM oct
                              INTERSECT
                              SELECT coupon_code FROM nov) i)
           AS intersect_rows,
       (SELECT COUNT(*) FROM (SELECT coupon_code FROM oct
                              UNION ALL
                              SELECT coupon_code FROM nov) u)
           AS union_all_rows;

-- ■ 12-34 MySQL: 같은 오류(번호만 다름)
-- 결과: 오류 1222
SELECT customer_id, name FROM customers
UNION
SELECT customer_id FROM orders;

-- ■ 12-35 MySQL: WITH ROLLUP, 행 수 같음
-- 예측: 1행 / 실제: 1행 (10)
SELECT COUNT(*) AS row_count
FROM (SELECT pay_method, status, COUNT(*) AS order_count
      FROM orders
      GROUP BY pay_method, status WITH ROLLUP) r;

-- ■ 12-37 MySQL: 같은 결과(같은 날은 함께 더합니다)
-- 예측: 4행 / 실제: 4행
WITH sales (sale_day, amount) AS (
    SELECT DATE '2026-11-01', 1000 UNION ALL
    SELECT DATE '2026-11-02', 500 UNION ALL
    SELECT DATE '2026-11-02', 300 UNION ALL
    SELECT DATE '2026-11-03', 200
)
SELECT sale_day,
       amount,
       SUM(amount) OVER (ORDER BY sale_day) AS running_sum
FROM sales
ORDER BY sale_day, amount DESC;

-- ■ 12-38 MySQL: 같은 결과
USE ch12_bank;

-- 예측: 4행 / 실제: 4행
SELECT txn_id,
       balance_after,
       balance_after - LAG(balance_after)
           OVER (ORDER BY txn_at) AS diff
FROM transactions
WHERE account_id = 10017
ORDER BY txn_at;

-- ■ 12-41 MySQL: 셀프 조인은 같은 결과
USE ch12_civic;

-- 예측: 1행 / 실제: 1행 (28)
SELECT COUNT(*) AS row_count
FROM regions c
INNER JOIN regions p ON p.region_id = c.parent_id;

-- ■ 12-44 MySQL: REGEXP_SUBSTR·REGEXP_REPLACE는 같음
-- (REGEXP_COUNT는 MySQL에 없습니다)
-- 예측: 1행 / 실제: 1행 (NOV, FALL-NOV)
SELECT REGEXP_SUBSTR('FALL2026-NOV11', '[A-Z]+', 1, 2) AS r1,
       REGEXP_REPLACE('FALL2026-NOV11', '[0-9]', '') AS r3;

-- 결과: 오류 1305
SELECT REGEXP_COUNT('FALL2026-NOV11', '[0-9]+') AS r2;
