SET NAMES utf8mb4;
-- 3장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 자정을 넘긴 접속과 접속 시간(분)
-- 로그아웃 날짜가 접속 날짜와 다르면 자정을 넘긴 것입니다.
-- 예측: 모름 / 실제: 96행
SELECT login_at,
       logout_at,
       TIMESTAMPDIFF(MINUTE, login_at, logout_at) AS play_minutes
FROM logins
WHERE DATE(login_at) <> DATE(logout_at)
ORDER BY login_at;

-- 로그아웃 기록이 없으면 접속 시간도 NULL입니다(11월 30일만).
-- 이런 행은 위 조건에서도 빠집니다. NULL과 견주면 '모름'이니까요.
-- 예측: 모름 / 실제: 6행
SELECT login_at,
       logout_at,
       TIMESTAMPDIFF(MINUTE, login_at, logout_at) AS play_minutes
FROM logins
WHERE logout_at IS NULL
  AND login_at >= '2026-11-30'
  AND login_at < '2026-12-01'
ORDER BY login_at;

-- 문제 2. 주말(토·일)에 완료된 결제
-- DAYOFWEEK는 일요일이 1, 토요일이 7입니다.
-- 예측: 모름 / 실제: 287행
SELECT purchase_id,
       player_id,
       purchased_at,
       DAYNAME(purchased_at) AS day_name,
       amount
FROM purchases
WHERE DAYOFWEEK(purchased_at) IN (1, 7)
  AND status = '완료'
ORDER BY purchased_at;
