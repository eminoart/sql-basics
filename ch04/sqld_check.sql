SET NAMES utf8mb4;
-- 4장 SQLD 맛보기 확인용: 실행해서 답을 맞춰 봅니다.
USE shop;

-- 문제 1. COUNT 세 가지 (customers, 고객 200명, 등급 NULL 5명)
-- 예측: 1행 / 실제: 1행 (200, 195, 4)
SELECT COUNT(*) AS row_count,
       COUNT(grade) AS grade_count,
       COUNT(DISTINCT grade) AS grade_kinds
FROM customers;

-- 견주기: DISTINCT로 본 등급 줄 수는 NULL까지 한 줄로 남습니다.
-- 예측: 4행 / 실제: 5행
SELECT DISTINCT grade
FROM customers
ORDER BY grade;

-- 문제 2. 오류가 나는 SQL 고르기
-- (가) WHERE에 집계 함수
-- 예측: 오류 / 결과: 오류 1111
SELECT status, COUNT(*) AS order_count
FROM orders
WHERE COUNT(*) > 100
GROUP BY status;

-- (나) GROUP BY에 없는 열
-- 예측: 오류 / 결과: 오류 1055
SELECT status, pay_method, COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- (다) HAVING에 집계 조건
-- 예측: 2행 / 실제: 2행
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
HAVING COUNT(*) > 100;

-- (라) ORDER BY에 집계 함수
-- 예측: 3행 / 실제: 3행
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY COUNT(*) DESC;
