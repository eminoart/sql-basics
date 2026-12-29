SET NAMES utf8mb4;
-- 1장 AI 검수: "새싹마켓 고객 명단을 뽑아 줘. 고객 수도 같이 보고 싶어."
-- 테이블: customers(customer_id, name, grade, city, join_date)
USE shop;

-- AI 응답(OpenAI gpt-6.2-sol, 2026-12-09) 그대로
-- COUNT(*) OVER ()는 윈도우 함수입니다. 7장에서 배웁니다.
-- 예측: 200행 / 실제: 200행
-- 마지막 열 total_customers도 행마다 200인지 봅니다.
SELECT
    customer_id,
    name,
    grade,
    city,
    join_date,
    COUNT(*) OVER () AS total_customers
FROM customers
ORDER BY customer_id;

-- 검산: 응답의 둘째 쿼리 그대로. 고객 수만 한 행으로 나옵니다.
-- 예측: 1행(total_customers 200) / 실제: 1행
SELECT COUNT(*) AS total_customers
FROM customers;

-- 함정: 고객을 이름으로만 세면 동명이인이 한 행으로 합쳐집니다.
-- 결과: 196행
SELECT DISTINCT name FROM customers;

-- 기본 키를 함께 꺼내면 고객 한 명이 한 행입니다.
-- 결과: 200행
SELECT customer_id, name FROM customers;
