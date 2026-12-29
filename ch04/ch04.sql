SET NAMES utf8mb4;
-- 4장 완성물: 집계 함수, GROUP BY·HAVING, 조건부 집계와 검산
-- 쿼리마다 '예측 / 실제'를 적습니다. 예측은 실행 전에 적습니다.
-- 한 행만 나오는 쿼리는 괄호 안에 실제 값을 적었습니다.

USE shop;

-- 여는 장면: 등급별 고객 수를 두 가지로 세기
-- 예측: 5행, 두 열이 같을 듯 / 실제: 5행
SELECT grade,
       COUNT(*) AS row_count,
       COUNT(grade) AS grade_count
FROM customers
GROUP BY grade
ORDER BY grade;

-- 여러 행을 한 줄로: 집계 함수

-- 2장에서 검산으로 구한 완료 주문 1,803건을 직접 셉니다.
-- 예측: 1803 / 실제: 1행 (1803)
SELECT COUNT(*) AS order_count
FROM orders
WHERE status = '완료';

-- 주문 2,003건이 한 줄로 접힙니다.
-- 예측: 1행 / 실제: 1행 (2003, 114096300, 6900, 408500)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales,
       MIN(total_amount) AS min_amount,
       MAX(total_amount) AS max_amount
FROM orders;

-- 완료 주문만 더한 매출
-- 예측: 114096300보다 작음 / 실제: 1행 (1803, 104072200)
SELECT COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- AVG는 NULL을 빼고 나눕니다. 배송일이 없는 주문은 빠집니다.
-- 예측: 2003으로 나눌 듯 / 실제: 1행 (2003, 1836, 2.4771)
SELECT COUNT(*) AS order_count,
       COUNT(delivered_date) AS delivered_count,
       AVG(DATEDIFF(delivered_date, order_date)) AS avg_days
FROM orders;

-- 배송일 없는 주문을 0으로 채우면 2003으로 나눠 평균이 작아집니다.
-- 예측: 2.4771 그대로 / 실제: 1행 (2.4771, 2.2706)
SELECT AVG(DATEDIFF(delivered_date, order_date)) AS avg_days,
       AVG(IFNULL(DATEDIFF(delivered_date, order_date), 0))
         AS avg_days_zero
FROM orders;

-- COUNT(*)와 COUNT(열)

-- 행 수, 등급이 있는 고객 수, 서로 다른 등급 수
-- 예측: 200, 200, 5 / 실제: 1행 (200, 195, 4)
SELECT COUNT(*) AS row_count,
       COUNT(grade) AS grade_count,
       COUNT(DISTINCT grade) AS grade_kinds
FROM customers;

-- 주문 건수와 주문한 사람 수
-- 예측: 200명쯤 / 실제: 1행 (2003, 191)
SELECT COUNT(*) AS order_count,
       COUNT(DISTINCT customer_id) AS customer_count
FROM orders;

-- 나누고, 계산하고, 합친다: GROUP BY

-- 상태별 주문 수. 검산: 1803 + 141 + 59 = 2003
-- 예측: 3행 / 실제: 3행
SELECT status,
       COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY status;

-- 월별 완료 매출. 검산: 다섯 달 합 = 104072200
-- 예측: 5행(7~11월) / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 열 둘로 묶기: 월 × 결제 수단. 검산: order_count 합 = 1803
-- 예측: 5달 × 3수단 = 15행 / 실제: 15행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       pay_method,
       COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
GROUP BY DATE_FORMAT(order_date, '%Y-%m'), pay_method
ORDER BY order_month, pay_method;

-- WHERE와 HAVING

-- 주문이 20건 이상인 날. 묶은 뒤 그룹을 거릅니다.
-- 예측: 몇 날 안 될 듯 / 실제: 12행
SELECT order_date,
       COUNT(*) AS order_count
FROM orders
GROUP BY order_date
HAVING COUNT(*) >= 20
ORDER BY order_date;

-- 25건 이상이면
-- 예측: 12행보다 적음 / 실제: 3행
SELECT order_date,
       COUNT(*) AS order_count
FROM orders
GROUP BY order_date
HAVING COUNT(*) >= 25
ORDER BY order_date;

-- WHERE로 완료만 남긴 뒤 묶으면 날마다 건수가 줄어듭니다.
-- 예측: 12행 / 실제: 9행
SELECT order_date,
       COUNT(*) AS order_count
FROM orders
WHERE status = '완료'
GROUP BY order_date
HAVING COUNT(*) >= 20
ORDER BY order_date;

-- 쓰는 순서와 처리 순서

-- 완료 주문을 결제 수단별로, 200건 이상인 수단만, 매출 큰 순
-- 예측: 2행 / 실제: 2행
SELECT pay_method,
       COUNT(*) AS order_count,
       SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료'
GROUP BY pay_method
HAVING COUNT(*) >= 200
ORDER BY total_sales DESC;

-- 따라 풀기: 월별로 완료·취소·환불 주문 수를 한 줄에

-- 예측: 5행 / 실제: 5행
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
       COUNT(*) AS order_count,
       SUM(CASE WHEN status = '완료' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN status = '취소' THEN 1 ELSE 0 END) AS canceled,
       SUM(CASE WHEN status = '환불' THEN 1 ELSE 0 END) AS refunded
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- 검산: 세 열을 전체로 다시 세면 2장의 숫자와 같아야 합니다.
-- 예측: 1803, 141, 59, 2003 / 실제: 1행 (1803, 141, 59, 2003)
SELECT SUM(CASE WHEN status = '완료' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN status = '취소' THEN 1 ELSE 0 END) AS canceled,
       SUM(CASE WHEN status = '환불' THEN 1 ELSE 0 END) AS refunded,
       COUNT(*) AS order_count
FROM orders;

-- 3장의 금액 구간을 셉니다. 검산: 세 구간 합 = 2003
-- 예측: 1행 / 실제: 1행 (652, 794, 557, 2003)
SELECT SUM(CASE WHEN total_amount < 30000 THEN 1 ELSE 0 END)
         AS small_count,
       SUM(CASE WHEN total_amount >= 30000
                 AND total_amount < 70000 THEN 1 ELSE 0 END)
         AS medium_count,
       SUM(CASE WHEN total_amount >= 70000 THEN 1 ELSE 0 END)
         AS large_count,
       COUNT(*) AS order_count
FROM orders;

-- 비율과 ROUND: MySQL의 /는 정수끼리 나눠도 소수가 나옵니다.
-- 예측: 0 / 실제: 1행 (0.2936, 0)
SELECT 588 / 2003 AS ratio,
       588 DIV 2003 AS int_div;

-- 쿠폰을 쓴 주문 비율(%)
-- 예측: 30쯤 / 실제: 1행 (588, 2003, 29.4)
SELECT COUNT(coupon_code) AS coupon_orders,
       COUNT(*) AS order_count,
       ROUND(100 * COUNT(coupon_code) / COUNT(*), 1) AS coupon_pct
FROM orders;

-- 장 끝 검산: 나눠 센 합 = 전체

-- 고객 전체. 여는 장면 row_count 합: 5 + 12 + 29 + 45 + 109
-- 예측: 200 / 실제: 1행 (200)
SELECT COUNT(*) AS customer_count
FROM customers;

-- 완료 매출 전체. 월별 total_sales 합과 같아야 합니다.
-- 21021600 + 19516900 + 19152500 + 18808800 + 25572400
-- 예측: 104072200 / 실제: 1행 (104072200)
SELECT SUM(total_amount) AS total_sales
FROM orders
WHERE status = '완료';

-- 5장 예고: 완료 주문에 주문상품 표를 붙여 total_amount를 더하면
-- 219815200이 나옵니다. 두 배 넘게 부풉니다. 붙이는 법은 5장에서.
