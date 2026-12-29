SET NAMES utf8mb4;
-- 15장 세린의 한 줄 질문에 Google Gemini가 준 쿼리입니다.
-- 요청: prompts/serin-coupon-prompt.txt
-- 응답 원문: ai_response.md (모델 gemini-3.8-flash, 2026-12-11)
-- 쿼리는 받은 글자 그대로 옮겼습니다(줄 끝 공백도 그대로).
-- 고친 쿼리는 fixed.sql에 따로 있습니다.
USE shop;

-- 응답 1. 쿠폰 적용 주문의 전체 매출 합계
-- 예측: 539, 31548500(완료만) / 실제: 1행 (588, 34546000)
SELECT 
    COUNT(order_id)       AS coupon_order_count, -- 쿠폰 사용 주문 건수
    SUM(total_amount)     AS total_sales         -- 총 매출
FROM 
    orders
WHERE 
    coupon_code IS NOT NULL 
    AND coupon_code != ''
    -- 취소/환불 주문 제외 (상태값은 실제 사용하는 코드에 맞게 수정하세요)
    AND status NOT IN ('CANCELLED', 'REFUNDED');

-- 응답 2. 쿠폰 코드별 매출 집계
-- 예측: 4행 / 실제: 4행
SELECT 
    coupon_code,
    COUNT(order_id)   AS order_count,
    SUM(total_amount) AS total_sales,
    AVG(total_amount) AS avg_order_value -- 객단가
FROM 
    orders
WHERE 
    coupon_code IS NOT NULL 
    AND coupon_code != ''
    AND status NOT IN ('CANCELLED', 'REFUNDED')
GROUP BY 
    coupon_code
ORDER BY 
    total_sales DESC;
