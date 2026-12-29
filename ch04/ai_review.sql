SET NAMES utf8mb4;
-- 4장 AI 검수: "새싹마켓 고객 등급별로 고객 수를 세어 줘."
-- 테이블: customers(customer_id, name, grade, city, join_date)
USE shop;

-- OpenAI gpt-6.2-sol 응답(2026-12-09, 원문 그대로)
-- 예측: 5행(등급 NULL 그룹 포함) / 실제: 5행
SELECT
    grade,
    COUNT(*) AS customer_count
FROM customers
GROUP BY grade
ORDER BY customer_count DESC;

-- 검산: 나눠 센 합 = 전체. 고객 전체를 한 번에 셉니다.
-- 위 결과의 합: 109 + 45 + 29 + 12 + 5 = 200
-- 예측: 200 / 실제: 1행 (200)
SELECT COUNT(*) AS customer_count
FROM customers;

-- 함정: 같은 묶음을 COUNT(grade)로 세면 NULL 그룹이 0입니다.
-- 합: 109 + 45 + 29 + 12 + 0 = 195. 전체 200과 안 맞습니다.
-- 예측: 5행 / 실제: 5행
SELECT
    grade,
    COUNT(grade) AS customer_count
FROM customers
GROUP BY grade
ORDER BY customer_count DESC;

-- Gemini(gemini-3.8-flash)는 COUNT(customer_id)를 썼습니다.
-- customer_id는 기본 키라 NULL이 없어 COUNT(*)와 같습니다.
-- 예측: 200, 195, 200 / 실제: 1행 (200, 195, 200)
SELECT COUNT(*) AS row_count,
       COUNT(grade) AS grade_count,
       COUNT(customer_id) AS id_count
FROM customers;
