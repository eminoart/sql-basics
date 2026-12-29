SET NAMES utf8mb4;
-- 4장 한 쿼리, 두 방언: MySQL 쪽 (Oracle 쪽은 8장에서 실행합니다)
USE shop;

-- 이 서버의 SQL 모드에 ONLY_FULL_GROUP_BY가 있는지(1이면 있음)
-- 있으면 GROUP BY에 없는 열을 SELECT에 쓸 때 오류 1055가 납니다.
-- 예측: 1 / 실제: 1행 (1)
SELECT @@sql_mode LIKE '%ONLY_FULL_GROUP_BY%' AS full_group_by;

-- GROUP BY에 열 별칭 쓰기: 본문 월별 완료 매출과 같은 결과
-- MySQL은 받습니다. Oracle은 버전에 따라 다릅니다(8장에서 확인).
-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY order_month
ORDER BY order_month;

-- 소계·합계 줄: MySQL은 WITH ROLLUP(8.4는 ROLLUP(status)도 됨).
-- Oracle은 GROUP BY ROLLUP(status) 꼴입니다(10장).
-- 예측: 3행 + 합계 1행 / 실제: 4행
SELECT status,
       COUNT(*) AS order_count
FROM orders
GROUP BY status WITH ROLLUP;

-- 합계 줄의 이름 칸은 NULL입니다.
-- 등급이 NULL인 그룹과 합계 줄이 둘 다 NULL로 보입니다.
-- 예측: 6행 / 실제: 6행
SELECT grade,
       COUNT(*) AS customer_count
FROM customers
GROUP BY grade WITH ROLLUP;
