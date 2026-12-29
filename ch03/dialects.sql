SET NAMES utf8mb4;
-- 3장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행합니다)
USE shop;

-- NULL 바꾸기: MySQL은 IFNULL, 둘 다 되는 건 COALESCE
-- Oracle: NVL(grade, '미정')
-- 예측: 5행 / 실제: 5행
SELECT customer_id,
       IFNULL(grade, '미정') AS by_ifnull,
       COALESCE(grade, '미정') AS by_coalesce
FROM customers
WHERE grade IS NULL
ORDER BY customer_id;

-- 글자 잇기: MySQL은 CONCAT. ||는 OR라 0이 나옵니다
-- (Workbench 화면은 false, 경고 포함).
-- Oracle: '새싹' || '마켓'
-- 예측: 1행 / 실제: 1행
SELECT CONCAT('새싹', '마켓') AS by_concat,
       '새싹' || '마켓' AS by_pipes;

-- 날짜를 글자로: MySQL은 DATE_FORMAT
-- Oracle: TO_CHAR(order_date, 'YYYY-MM')
-- 예측: 1행 / 실제: 1행
SELECT order_id,
       order_date,
       DATE_FORMAT(order_date, '%Y-%m') AS order_ym
FROM orders
WHERE order_id = 12000;

-- 지금 시각: MySQL은 NOW(). 실행할 때마다 값이 다릅니다.
-- Oracle: SYSDATE
-- MySQL에서 괄호 없이 SYSDATE만 치면 오류 1054입니다.
-- 예측: 1행 / 실제: 1행
SELECT NOW() AS now_time;

-- 값에 따라 바꾸기: CASE는 두 DBMS 모두 됩니다.
-- Oracle에는 DECODE(status, '완료', '매출', '매출 아님')도 있습니다.
-- 예측: 3행 / 실제: 3행
SELECT order_id,
       status,
       CASE status
         WHEN '완료' THEN '매출'
         ELSE '매출 아님'
       END AS sales_flag
FROM orders
WHERE order_date = '2026-11-30'
ORDER BY order_id
LIMIT 3;
