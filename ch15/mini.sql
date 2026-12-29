SET NAMES utf8mb4;
-- 15장 작은 검증용 데이터: 손으로 셀 수 있는 주문 10건
-- 6장 WITH 안에 SELECT … UNION ALL …로 표를 만듭니다. 테이블을
-- 만들지 않습니다. 이름을 orders로 붙여, AI 쿼리를 한 글자도 바꾸지
-- 않고 그 아래에 얹습니다(WITH 이름이 진짜 orders 테이블을 가립니다).
--
-- 손으로 센 정답
--  쿠폰을 쓴 주문(NULL도 ''도 아님): 1·2·5·6·7번, 5건 100,000원
--  그 가운데 완료: 1·2·7번, 3건 75,000원  ← 맞는 답
--  섞이면 안 되는 것: 5번 취소 10,000원, 6번 환불 15,000원
--  4번은 쿠폰 칸이 ''(빈 문자열)라 쿠폰을 안 쓴 주문으로 봅니다.
USE shop;

-- 먼저 10건을 눈으로 봅니다.
-- 예측: 10행 / 실제: 10행
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT * FROM orders;

-- OpenAI 쿼리를 그대로 얹습니다.
-- 예측: 75000 / 실제: 1행 (100000)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE coupon_code IS NOT NULL
  AND TRIM(coupon_code) <> '';

-- Gemini 응답 1을 그대로 얹습니다.
-- 예측: 3, 75000 / 실제: 1행 (5, 100000)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT 
    COUNT(order_id)       AS coupon_order_count, -- 쿠폰 사용 주문 건수
    SUM(total_amount)     AS total_sales         -- 총 매출
FROM 
    orders
WHERE 
    coupon_code IS NOT NULL 
    AND coupon_code != ''
    -- 취소/환불 주문 제외 (상태값은 실제 사용하는 코드에 맞게 수정합니다)
    AND status NOT IN ('CANCELLED', 'REFUNDED');

-- 쿠폰 칸을 COUNT(열)로만 세면 ''까지 쿠폰으로 셉니다(NULL만 빠집니다).
-- 예측: 1행 (6, 5) / 실제: 1행 (6, 5)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT COUNT(coupon_code) AS not_null,
       SUM(CASE WHEN coupon_code <> ''
                THEN 1 ELSE 0 END) AS used_coupon
FROM orders;

-- 고친 쿼리(fixed.sql)를 얹습니다.
-- 예측: 1행 (3, 75000) / 실제: 1행 (3, 75000)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT COUNT(order_id) AS coupon_orders,
       SUM(total_amount) AS coupon_sales
FROM orders
WHERE coupon_code IS NOT NULL
  AND coupon_code <> ''
  AND status = '완료';

-- 요청서로 다시 받은 OpenAI 쿼리(v2)를 그대로 얹습니다.
-- 예측: 1행 (3, 75000) / 실제: 1행 (3, 75000)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT
    COUNT(*) AS coupon_orders,
    COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND CHAR_LENGTH(coupon_code) > 0;

-- 요청서로 다시 받은 Gemini 쿼리(v2)를 그대로 얹습니다.
-- 예측: 1행 (3, 75000) / 실제: 1행 (3, 75000)
WITH orders AS (
  SELECT 1 AS order_id, '완료' AS status,
         'NOV11' AS coupon_code, 30000 AS total_amount
  UNION ALL SELECT  2, '완료', 'FALL2026',  20000
  UNION ALL SELECT  3, '완료', NULL,        50000
  UNION ALL SELECT  4, '완료', '',          40000
  UNION ALL SELECT  5, '취소', 'NOV11',     10000
  UNION ALL SELECT  6, '환불', 'WELCOME10', 15000
  UNION ALL SELECT  7, '완료', 'WELCOME10', 25000
  UNION ALL SELECT  8, '취소', NULL,        12000
  UNION ALL SELECT  9, '완료', NULL,        18000
  UNION ALL SELECT 10, '환불', NULL,         9000
)
SELECT 
    COUNT(*) AS coupon_orders,
    COALESCE(SUM(total_amount), 0) AS coupon_sales
FROM orders
WHERE status = '완료'
  AND coupon_code IS NOT NULL
  AND coupon_code <> '';
