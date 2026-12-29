SET NAMES utf8mb4;
-- 3장 AI 검수: "별빛농장에서 2026년 11월 한 달 동안의 접속 기록을
-- 뽑아 줘."
-- 테이블: logins(login_id, player_id, login_at, logout_at)
USE game;

-- OpenAI gpt-6.2-sol 응답(2026-12-09, 원문 그대로)
-- 1,000행이 넘어 화면으로는 못 셉니다. 아래 검산으로 판정합니다.
-- 예측: 11월 전부 / 화면: 1000 + 다음 쪽 / 실제: 4,204행
SELECT login_id, player_id, login_at, logout_at
FROM logins
WHERE login_at >= '2026-11-01 00:00:00'
  AND login_at <  '2026-12-01 00:00:00'
ORDER BY login_at, login_id;

-- 응답 끝의 UTC→한국 시간 범위는 쓰지 않습니다. login_at은
-- DATETIME이라 어느 나라 시각인지 정보가 없습니다.

-- 검산 1: 응답의 WHERE로 가장 늦은 접속 5건.
-- 첫 행이 11월 30일 23:59:59면 30일 밤까지 들어온 것입니다.
-- 예측: 5행 / 실제: 5행
SELECT player_id,
       login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time
FROM logins
WHERE login_at >= '2026-11-01 00:00:00'
  AND login_at <  '2026-12-01 00:00:00'
ORDER BY login_at DESC
LIMIT 5;

-- 검산 2: 경계 시각 세 개에 응답의 WHERE를 붙입니다.
-- 10월 31일 23:59:59는 빠지고 둘만 남아야 합니다.
-- 예측: 2행 / 실제: 2행
SELECT login_at,
       DATE_FORMAT(login_at, '%Y-%m-%d %H:%i:%s') AS login_time,
       logout_at
FROM logins
WHERE login_at IN ('2026-10-31 23:59:59',
                   '2026-11-01 00:00:00',
                   '2026-11-30 23:59:59')
  AND login_at >= '2026-11-01 00:00:00'
  AND login_at <  '2026-12-01 00:00:00';

-- 검산 3: 12월 1일 0시 정각 접속은 데이터에 없습니다.
-- 값 하나로 응답의 끝 조건(미만)과 BETWEEN을 견줍니다.
-- 1이면 들어가고 0이면 빠집니다(Workbench 화면은 true/false).
-- 예측: 1행 / 실제: 1행
SELECT CAST('2026-12-01 00:00:00' AS DATETIME)
         < '2026-12-01 00:00:00' AS by_response,
       CAST('2026-12-01 00:00:00' AS DATETIME)
         BETWEEN '2026-11-01' AND '2026-12-01' AS by_between;

-- 검산 4는 눈으로 합니다. 응답은 login_at을 그대로 견줬습니다.
-- DATE(login_at)·MONTH(login_at)처럼 열을 감싸지 않았습니다.

-- Gemini(gemini-3.8-flash)도 WHERE 조건이 같습니다.
-- 줄 나눔·띄어쓰기와 ORDER BY login_at ASC만 다릅니다.
-- 덧붙인 '11월에 걸친 접속' 조건은 뺍니다. 이 장에서는 접속한 시각 기준.
