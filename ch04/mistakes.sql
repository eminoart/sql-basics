SET NAMES utf8mb4;
-- 4장 자주 하는 실수: 4·5번은 오류, 나머지는 오류 없이 틀립니다.
USE shop;

-- 1. [오류 없이 틀림] 고객 수를 COUNT(grade)로 셈.
-- 등급이 NULL인 5명이 빠집니다.
-- 예측: 200 / 실제: 1행 (195)
SELECT COUNT(grade) AS customer_count
FROM customers;

-- 2. [오류 없이 틀림] SUM(DISTINCT)로 매출을 더함.
-- 금액이 같은 주문이 한 번만 더해집니다.
-- 예측: 104072200 / 실제: 1행 (44150800)
SELECT SUM(DISTINCT total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- 3. [오류 없이 틀림] 배송일 없는 주문을 0으로 채운 뒤 평균.
-- 배송 전·취소 주문이 '0일 배송'으로 들어갑니다.
-- 예측: 2.4771 / 실제: 1행 (2.2706)
SELECT AVG(IFNULL(DATEDIFF(delivered_date, order_date), 0))
         AS avg_days
FROM orders;

-- 4. [오류] WHERE에 집계 함수. 조건은 묶은 뒤 HAVING에.
-- 예측: 12행 / 결과: 오류 1111
SELECT order_date,
       COUNT(*) AS order_count
FROM orders
WHERE COUNT(*) >= 20
GROUP BY order_date;

-- 5. [오류] GROUP BY에 없는 열(name)을 SELECT에 씀.
-- 등급 하나에 이름이 여럿이라 무엇을 보일지 모릅니다.
-- 예측: 5행 / 결과: 오류 1055
SELECT grade,
       name,
       COUNT(*) AS customer_count
FROM customers
GROUP BY grade;
