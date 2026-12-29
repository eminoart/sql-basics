SET NAMES utf8mb4;
-- 2장 AI 검수: "새싹마켓에서 VIP가 아닌 고객 목록을 뽑아 줘."
-- 테이블: customers(customer_id, name, grade, city, join_date)
USE shop;

-- AI 응답(OpenAI gpt-6.2-sol, 2026-12-09) 그대로
-- 예측: 200 - 12 = 188행? / 실제: 183행
SELECT customer_id, name, grade, city, join_date
FROM customers
WHERE grade <> 'VIP';

-- 검산 1: 고객 전체
-- 예측: 200행 / 실제: 200행
SELECT customer_id FROM customers;

-- 검산 2: VIP 고객
-- 예측: 12행(장 첫머리) / 실제: 12행
SELECT customer_id FROM customers WHERE grade = 'VIP';

-- 200 - 12 = 188인데 183행입니다. 빠진 5명을 찾습니다.
-- 예측: 5행 / 실제: 5행
SELECT customer_id, name, grade
FROM customers
WHERE grade IS NULL;

-- 고친 쿼리: 등급이 NULL인 고객도 넣습니다.
-- 응답 끝에 덧붙은 말에만 있던 조건입니다.
-- Gemini(gemini-3.8-flash)는 처음부터 OR grade IS NULL을 넣었습니다.
-- 예측: 188행 / 실제: 188행
SELECT customer_id, name, grade, city, join_date
FROM customers
WHERE grade <> 'VIP' OR grade IS NULL;

-- 덧붙임(AI 응답 아님): 괄호가 빠진 조건. mistakes.sql 3번과 같습니다.
-- "취소나 환불된 카드 주문"을 뽑으려 했습니다.
-- 예측: 106행 / 실제: 173행
SELECT order_id, status, pay_method
FROM orders
WHERE status = '취소' OR status = '환불' AND pay_method = '카드';

-- 고친 쿼리
-- 예측: 106행 / 실제: 106행
SELECT order_id, status, pay_method
FROM orders
WHERE status IN ('취소', '환불')
  AND pay_method = '카드';
