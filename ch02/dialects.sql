SET NAMES utf8mb4;
-- 2장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행합니다)
USE shop;

-- NULL 정렬 위치: MySQL은 오름차순에서 NULL이 맨 앞입니다.
-- (Oracle은 맨 뒤)
-- 예측: 7행 / 실제: 7행
SELECT customer_id, name, grade
FROM customers
ORDER BY grade, customer_id
LIMIT 7;

-- 내림차순이면 NULL이 맨 뒤로 갑니다.
-- 예측: 7행 / 실제: 7행
SELECT customer_id, name, grade
FROM customers
ORDER BY grade DESC, customer_id
LIMIT 7;

-- MySQL에는 NULLS FIRST·NULLS LAST가 없습니다.
-- 예측: 오류 / 결과: 오류 1064
SELECT customer_id, name, grade
FROM customers
ORDER BY grade NULLS LAST
LIMIT 7;

-- 앞 N행: MySQL은 LIMIT
-- 예측: 5행 / 실제: 5행
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
LIMIT 5;

-- Oracle의 FETCH FIRST는 MySQL에서 문법 오류입니다.
-- 예측: 오류 / 결과: 오류 1064
SELECT order_id, total_amount
FROM orders
ORDER BY total_amount DESC
FETCH FIRST 5 ROWS ONLY;

-- 빈 문자열과 NULL: MySQL은 둘을 다르게 봅니다.
-- (Oracle은 ''를 NULL로 다룹니다)
USE civic;

-- 예측: 183행 / 실제: 183행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date IS NULL;

-- 예측: 38행 / 실제: 38행
SELECT complaint_id, status, processed_date
FROM complaints
WHERE processed_date = '';
