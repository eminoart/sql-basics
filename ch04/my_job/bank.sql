SET NAMES utf8mb4;
-- 4장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. 상품 종류별 계좌 수와 마감 잔액 합
-- 검산: 계좌 수 합 = 536, 잔액 합 = 2604294400
-- 예측: 3행 / 실제: 3행
SELECT product_type,
       COUNT(*) AS account_count,
       SUM(balance) AS total_balance
FROM accounts
GROUP BY product_type
ORDER BY product_type;

-- 검산: 전체
-- 예측: 1행 / 실제: 1행 (536, 2604294400)
SELECT COUNT(*) AS account_count,
       SUM(balance) AS total_balance
FROM accounts;

-- 문제 2. 금리 평균. 입출금 계좌는 금리가 NULL입니다.
-- AVG는 금리가 있는 194개로, 0으로 채우면 536개로 나눕니다.
-- 예측: 1행 / 실제: 1행 (536, 194, 3.275258, 1.185448)
SELECT COUNT(*) AS account_count,
       COUNT(interest_rate) AS rate_count,
       AVG(interest_rate) AS avg_rate,
       AVG(IFNULL(interest_rate, 0)) AS avg_rate_zero
FROM accounts;
