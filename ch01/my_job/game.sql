SET NAMES utf8mb4;
-- 1장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. logins의 한 행은 무엇인가요?
-- 한 행 = 접속 1번이에요. 플레이어 1명이 여러 번 접속해요.
-- 결과: 5행
SELECT * FROM logins LIMIT 5;

-- 접속 기록은 6,576행인데, 접속한 플레이어 번호는 600개예요.
-- 결과: 600행
SELECT DISTINCT player_id FROM logins;

-- 문제 2. purchases에서 한 개당 결제 금액을 계산해요.
-- 정수끼리 나눠도 소수가 나와요(예: 2200.0000).
-- 결과: 5행
SELECT purchase_id,
       item_id,
       quantity,
       amount,
       amount / quantity AS amount_per_unit
FROM purchases
LIMIT 5;
