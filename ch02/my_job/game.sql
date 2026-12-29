SET NAMES utf8mb4;
-- 2장 내 직무로 풀기: 게임(별빛농장)
USE game;

-- 문제 1. 로그아웃 기록이 없는 접속(비정상 종료)
-- 예측: 모름 / 실제: 134행
SELECT login_id, player_id, login_at, logout_at
FROM logins
WHERE logout_at IS NULL;

-- 문제 2. 레벨 상위 10명. 레벨이 같으면 경험치가 많은 순
-- 56번과 401번은 레벨·경험치가 같아 player_id를 셋째 기준으로
-- 넣어 순서를 고정합니다(동점은 7장에서).
-- 예측: 10행 / 실제: 10행
SELECT player_id, nickname, level, exp
FROM players
ORDER BY level DESC, exp DESC, player_id
LIMIT 10;
