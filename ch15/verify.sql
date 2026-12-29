SET NAMES utf8mb4;
-- 15장 검증 다섯 가지: AI가 준 쿠폰 매출 쿼리를 대 봅니다.
-- 순서는 7장 '1부를 마치며'와 같습니다(행 수 · 기준 숫자 · 경계값 ·
-- NULL · 중복). 데이터는 읽기만 합니다.
USE shop;

-- ■ 1. 행 수: AI 쿼리가 몇 건을 더했나
-- 1a. AI 조건(쿠폰을 썼다)으로 센 주문 수. 상태 조건이 없습니다.
-- 예측: 539(완료한 쿠폰 주문) / 실제: 1행 (588)
SELECT COUNT(*) AS ai_orders
FROM orders
WHERE coupon_code IS NOT NULL
  AND coupon_code <> '';

-- 1b. 그 588건을 상태별로 나눠 봅니다.
-- 예측: 3행 / 실제: 3행
SELECT status,
       COUNT(*) AS orders,
       SUM(total_amount) AS sales
FROM orders
WHERE coupon_code IS NOT NULL
GROUP BY status
ORDER BY status;

-- 1c. Gemini가 뺀다고 한 상태 값이 데이터에 있나.
-- 예측: 1행 (0) / 실제: 1행 (0)
SELECT COUNT(*) AS excluded
FROM orders
WHERE status IN ('CANCELLED', 'REFUNDED');

-- 1d. 상태 열에 실제로 든 값
-- 예측: 3행 / 실제: 3행
SELECT DISTINCT status
FROM orders
ORDER BY status;

-- ■ 2. 기준 숫자: 나눠 센 수를 더하면 전체와 맞나
-- 2a. 쿠폰을 쓴 주문 수(상태 무관)와 전체 주문 수
-- 예측: 1행 (588, 2003) / 실제: 1행 (588, 2003)
SELECT COUNT(coupon_code) AS coupon_orders,
       COUNT(*) AS all_orders
FROM orders;

-- 2b. 완료 매출(4장 104,072,200)을 쿠폰 쓴 것과 안 쓴 것으로 나눠
-- 더하면 전체와 같은가
-- 예측: 104072200 / 실제: 1행 (31548500, 72523700, 104072200)
SELECT SUM(CASE WHEN coupon_code IS NOT NULL
                THEN total_amount ELSE 0 END) AS coupon_sales,
       SUM(CASE WHEN coupon_code IS NULL
                THEN total_amount ELSE 0 END) AS no_coupon_sales,
       SUM(total_amount) AS done_sales
FROM orders
WHERE status = '완료';

-- ■ 3. 경계값: 기간 끝에 걸린 주문이 들어갔나
-- 3a. 질문에 기간이 없으니 전체 기간이 다 들어갔는지 봅니다.
-- 예측: 1행 / 실제: 1행 (2026-07-01, 2026-11-30)
SELECT MIN(order_date) AS first_day,
       MAX(order_date) AS last_day
FROM orders;

-- 3b. AI 쿼리가 더한 주문(쿠폰을 쓴 주문)의 첫날과 마지막 날
-- 예측: 1행 / 실제: 1행 (2026-07-01, 2026-11-30)
SELECT MIN(order_date) AS first_day,
       MAX(order_date) AS last_day
FROM orders
WHERE coupon_code IS NOT NULL;

-- ■ 4. NULL: 쿠폰을 안 쓴 주문은 무엇으로 들어 있나
-- NULL 수와 빈 문자열('') 수를 따로 셉니다. 금액 NULL도 봅니다.
-- 예측: 1행 / 실제: 1행 (1415, 0, 0, 0)
SELECT COUNT(*) - COUNT(coupon_code) AS null_coupon,
       SUM(CASE WHEN coupon_code = ''
                THEN 1 ELSE 0 END) AS empty_coupon,
       SUM(CASE WHEN TRIM(coupon_code) = ''
                THEN 1 ELSE 0 END) AS blank_coupon,
       COUNT(*) - COUNT(total_amount) AS null_amount
FROM orders;

-- ■ 5. 중복: 같은 주문이 두 번 더해지지 않나
-- 5a. AI 쿼리는 orders만 씁니다. 주문 하나가 한 행입니다.
-- 예측: 1행 (588, 588) / 실제: 1행 (588, 588)
SELECT COUNT(*) AS rows_counted,
       COUNT(DISTINCT order_id) AS orders
FROM orders
WHERE coupon_code IS NOT NULL;

-- 5b. 주문상품과 이었다면: 주문 금액이 상품 줄 수만큼 더해집니다.
-- 예측: 1행 / 실제: 1행 (1029, 588, 75447500, 34544000)
SELECT COUNT(*) AS joined_rows,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(o.total_amount) AS inflated_sales,
       SUM(i.quantity * i.unit_price) AS item_sales
FROM orders o
INNER JOIN order_items i ON i.order_id = o.order_id
WHERE o.coupon_code IS NOT NULL;
