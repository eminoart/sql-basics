SET NAMES utf8mb4;
-- 1장 내 직무로 풀기: 금융(다온은행)
USE bank;

-- 문제 1. accounts의 한 행은 무엇이고, 상품 종류는 몇 가지인가요?
-- 한 행 = 계좌 1개입니다. 고객 1명이 계좌를 여러 개 가질 수 있습니다.
-- 결과: 5행
SELECT * FROM accounts LIMIT 5;

-- 결과: 3행
SELECT DISTINCT product_type FROM accounts;

-- 문제 2. transactions의 한 행은 무엇이고, 거래 종류는 몇 가지인가요?
-- 한 행 = 계좌에 찍힌 거래 1줄입니다. 이체는 보낸 쪽과 받은 쪽 2줄이 생기고
-- 같은 transfer_id로 묶입니다.
-- 결과: 5행
SELECT txn_id, account_id, txn_at, txn_type, amount, transfer_id
FROM transactions
LIMIT 5;

-- 결과: 4행
SELECT DISTINCT txn_type FROM transactions;
