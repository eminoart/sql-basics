SET NAMES utf8mb4;
-- 15장 요청서로 다시 받은 쿼리(v2)를 다섯 가지로 대 봅니다.
-- 데이터에 관한 확인(기준 숫자 2b, 경계값 3, NULL 4)은 verify.sql
-- 결과를 그대로 씁니다. 여기서는 v2 조건에서 달라지는 것만 봅니다.
USE shop;

-- ■ 1. 행 수: v2 조건으로 더한 주문을 상태별로 나눠 봅니다.
-- 예측: 1행 (완료, 539, 31548500) / 실제: 1행 (완료, 539, 31548500)
SELECT status,
       COUNT(*) AS orders,
       SUM(total_amount) AS sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND coupon_code <> ''
GROUP BY status;

-- ■ 4. NULL: 빈 쿠폰을 거르는 세 방법이 이 데이터에서 같은 수를 내나
-- OpenAI v2는 CHAR_LENGTH, Gemini v2는 <> '', OpenAI 첫 답은 TRIM
-- 예측: 1행 (588, 588, 588) / 실제: 1행 (588, 588, 588)
SELECT SUM(CASE WHEN CHAR_LENGTH(coupon_code) > 0
                THEN 1 ELSE 0 END) AS by_length,
       SUM(CASE WHEN coupon_code <> ''
                THEN 1 ELSE 0 END) AS by_not_empty,
       SUM(CASE WHEN TRIM(coupon_code) <> ''
                THEN 1 ELSE 0 END) AS by_trim
FROM orders;

-- ■ 5. 중복: v2 조건에서도 주문 하나가 한 번만 더해지나
-- 예측: 1행 (539, 539) / 실제: 1행 (539, 539)
SELECT COUNT(*) AS rows_counted,
       COUNT(DISTINCT order_id) AS orders
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND coupon_code <> '';
