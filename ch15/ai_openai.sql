SET NAMES utf8mb4;
-- 15장 세린의 한 줄 질문에 OpenAI가 준 쿼리입니다.
-- 요청: prompts/serin-coupon-prompt.txt
-- 응답 원문: ai_response.md (모델 gpt-6.2-sol, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 고친 쿼리는 fixed.sql에 따로 있습니다.
USE shop;

-- 쿠폰 쓴 주문의 매출(상태 조건 없음)
-- 예측: 31548500(완료만) / 실제: 1행 (34546000)
SELECT COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE coupon_code IS NOT NULL
  AND TRIM(coupon_code) <> '';
