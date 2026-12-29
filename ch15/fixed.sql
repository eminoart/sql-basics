SET NAMES utf8mb4;
-- 15장 고친 쿼리: 쿠폰 쓴 주문의 매출(완료한 주문만)
-- Gemini 응답 1을 바탕으로 상태 조건을 이 데이터의 값('완료')으로
-- 바꾸고, 열 이름을 요청서의 출력 명세에 맞췄습니다.
-- 검증 다섯 가지는 verify.sql, 기록은 verify_log.md에 있습니다.
USE shop;

-- 예측: 1행 (539, 31548500) / 실제: 1행 (539, 31548500)
SELECT COUNT(order_id) AS coupon_orders,
       SUM(total_amount) AS coupon_sales
FROM orders
WHERE coupon_code IS NOT NULL
  AND coupon_code <> ''
  AND status = '완료';

-- 다른 길로 한 번 더: 완료 매출에서 쿠폰을 안 쓴 완료 매출을 뺍니다.
-- 예측: 1행 (31548500) / 실제: 1행 (31548500)
SELECT 104072200 - SUM(total_amount) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NULL;
