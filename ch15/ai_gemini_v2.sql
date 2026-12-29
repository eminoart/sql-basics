SET NAMES utf8mb4;
-- 15장 세린이 요청서로 다시 물은 질문에 Google Gemini가 준 쿼리입니다.
-- 요청: prompts/serin-coupon-v2-prompt.txt
-- 응답 원문: ai_response.md 'v2' (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
USE shop;

-- 쿠폰 쓴 완료 주문의 건수와 매출
-- 예측: 1행 (539, 31548500) / 실제: 1행 (539, 31548500)
SELECT 
    COUNT(*) AS coupon_orders,
    COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND coupon_code <> '';
