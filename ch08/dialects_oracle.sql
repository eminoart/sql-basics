-- 8장 대조표 Oracle 쪽: 1부 쿼리 열 개 (D1~D10)
-- oracle_setup.sql을 넣은 뒤 실행합니다. 숫자는 MySQL 작은 판과 같습니다.
-- 같은 번호의 MySQL 쪽은 dialects_mysql.sql, 표는 dialects.md.

-- D1 (1장) 표 없이 계산하기: 시험에서는 FROM DUAL
-- 예측: 1행 / 실제: 1행 (2)
SELECT 1 + 1 AS result FROM DUAL;

-- D2 (2장) 금액 상위 3건: LIMIT 대신 FETCH FIRST
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
FETCH FIRST 3 ROWS ONLY;

-- D3 (2장) 등급 오름차순 첫 행: NULL은 맨 뒤
-- 예측: 1행 / 실제: 1행 (65, VIP)
SELECT customer_id, grade
FROM customers
ORDER BY grade, customer_id
FETCH FIRST 1 ROWS ONLY;

-- D3 고침: MySQL처럼 NULL을 앞에 두려면 NULLS FIRST
-- 예측: 1행 / 실제: 1행 (30, NULL)
SELECT customer_id, grade
FROM customers
ORDER BY grade NULLS FIRST, customer_id
FETCH FIRST 1 ROWS ONLY;

-- D4 (2·3장) 빈 문자열은 NULL인가
-- 예측: 1행 / 실제: 1행 (NULL, NULL)
SELECT CASE WHEN '' IS NULL THEN 'NULL' ELSE '값' END AS empty_is,
       LENGTH('') AS empty_length
FROM DUAL;

-- D5 (3장) NULL 바꾸기: IFNULL 대신 NVL
-- 예측: 1행 / 실제: 1행 (30, 미정)
SELECT customer_id, NVL(grade, '미정') AS grade_label
FROM customers
WHERE grade IS NULL;

-- D6 (3장) 글자 잇기: ||
-- 예측: 1행 / 실제: 1행 (30, 한주서 / 대전)
SELECT customer_id, name || ' / ' || city AS label
FROM customers
WHERE customer_id = 30;

-- D7 (3·4장) 11월 완료 매출: DATE '…'와 TO_CHAR
-- 예측: 1행 / 실제: 1행 (2026-11, 13, 814200)
SELECT TO_CHAR(order_date, 'YYYY-MM') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
  AND order_date >= DATE '2026-11-01'
  AND order_date < DATE '2026-12-01'
GROUP BY TO_CHAR(order_date, 'YYYY-MM');

-- D8 (5장) 고객 표와 이은 완료 매출: 표 별칭에 AS 없이
-- 예측: 1행 / 실제: 1행 (2115400)
SELECT SUM(o.total_amount) AS total_sales
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = '완료';

-- D9 (6장) 주문이 없는 고객: MINUS (21c부터 EXCEPT도 됨)
-- 예측: 4행 / 실제: 4행
SELECT customer_id FROM customers
MINUS
SELECT customer_id FROM orders
ORDER BY customer_id;

-- D10 (7장) 상태별 가장 큰 주문: 윈도우 함수는 같습니다
-- 예측: 3행 / 실제: 3행
SELECT status, order_id, total_amount
FROM (
    SELECT status, order_id, total_amount,
           RANK() OVER (PARTITION BY status
                        ORDER BY total_amount DESC) AS rnk
    FROM orders
) r
WHERE rnk = 1
ORDER BY status;

-- 덧붙임 (3장) 글자 잇기와 NULL: 등급이 NULL인 30번
-- Oracle은 NULL을 빈 글자처럼 이어요(CONCAT도 ||도). MySQL은 NULL.
-- 예측: 1행 / 실제: 1행 (30, 한주서/, 한주서/)
SELECT customer_id,
       CONCAT(name, '/', grade) AS by_concat,
       name || '/' || grade AS by_pipes
FROM customers
WHERE customer_id = 30;
