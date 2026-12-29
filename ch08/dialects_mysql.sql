SET NAMES utf8mb4;
-- 8장 대조표 MySQL 쪽: 1부 쿼리 열 개 (D1~D10)
-- 새싹마켓 작은 판(data/mini/shop_mini.sql)을 넣은 곳에서 실행합니다.
-- 같은 번호의 Oracle 쪽은 dialects_oracle.sql, 표는 dialects.md.

-- D1 (1장) 표 없이 계산하기
-- 예측: 1행 / 실제: 1행 (2)
SELECT 1 + 1 AS result;

-- D2 (2장) 금액 상위 3건
-- 예측: 3행 / 실제: 3행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
LIMIT 3;

-- D3 (2장) 등급 오름차순 첫 행: NULL은 맨 앞
-- 예측: 1행 / 실제: 1행 (30, NULL)
SELECT customer_id, grade
FROM customers
ORDER BY grade, customer_id
LIMIT 1;

-- D4 (2·3장) 빈 문자열은 NULL인가
-- 예측: 1행 / 실제: 1행 (값, 0)
SELECT CASE WHEN '' IS NULL THEN 'NULL' ELSE '값' END AS empty_is,
       CHAR_LENGTH('') AS empty_length;

-- D5 (3장) NULL 바꾸기
-- 예측: 1행 / 실제: 1행 (30, 미정)
SELECT customer_id, IFNULL(grade, '미정') AS grade_label
FROM customers
WHERE grade IS NULL;

-- D6 (3장) 글자 잇기
-- 예측: 1행 / 실제: 1행 (30, 한주서 / 대전)
SELECT customer_id, CONCAT(name, ' / ', city) AS label
FROM customers
WHERE customer_id = 30;

-- D7 (3·4장) 11월 완료 매출: 날짜 조건과 월 글자
-- 예측: 1행 / 실제: 1행 (2026-11, 13, 814200)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
  AND order_date >= '2026-11-01'
  AND order_date < '2026-12-01'
GROUP BY DATE_FORMAT(order_date, '%Y-%m');

-- D8 (5장) 고객 표와 이은 완료 매출: 표 별칭에 AS
-- 예측: 1행 / 실제: 1행 (2115400)
SELECT SUM(o.total_amount) AS total_sales
FROM orders AS o
INNER JOIN customers AS c ON o.customer_id = c.customer_id
WHERE o.status = '완료';

-- D9 (6장) 주문이 없는 고객: 빼기
-- 예측: 4행 / 실제: 4행
SELECT customer_id FROM customers
EXCEPT
SELECT customer_id FROM orders
ORDER BY customer_id;

-- D10 (7장) 상태별 가장 큰 주문: 윈도우 함수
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
-- D6은 city에 NULL이 없어 같았습니다. NULL을 이으면 결과도 NULL.
-- 예측: 1행 / 실제: 1행 (30, NULL)
SELECT customer_id, CONCAT(name, '/', grade) AS label
FROM customers
WHERE customer_id = 30;
