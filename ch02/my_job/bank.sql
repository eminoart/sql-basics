SET NAMES utf8mb4;
-- 2장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. 해지한 계좌. 해지하지 않았으면 closed_date가 NULL입니다.
-- 예측: 모름 / 실제: 29행
SELECT account_id, customer_id, product_type, closed_date
FROM accounts
WHERE closed_date IS NOT NULL;

-- 문제 2. 금리가 3% 미만인 계좌
-- 예측: 입출금 계좌도 나올 듯 / 실제: 20행
SELECT account_id, product_type, interest_rate
FROM accounts
WHERE interest_rate < 3;

-- 입출금 계좌는 금리가 NULL이라 비교 결과가 '모름'입니다.
-- 그래서 위 결과에 없습니다.
-- 예측: 모름 / 실제: 342행
SELECT account_id, product_type, interest_rate
FROM accounts
WHERE interest_rate IS NULL;

-- 금리가 없는 계좌까지 함께 보려면 NULL도 묻습니다: 20 + 342
-- 예측: 362행 / 실제: 362행
SELECT account_id, product_type, interest_rate
FROM accounts
WHERE interest_rate < 3 OR interest_rate IS NULL;
