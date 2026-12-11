SET NAMES utf8mb4;
-- 17장 정리: 이 장에서 만든 인덱스를 지운다
-- game.events는 17장에서만 쓰는 표라 다른 장의 기준 숫자는 바뀌지
-- 않는다(0장 데이터에 없는 표). 표는 남겨 두어도 된다.

USE game;

DROP INDEX idx_events_at ON events;
DROP INDEX idx_events_player_at ON events;

-- ai_review.sql에서 만든 AI 인덱스 둘. AI 확인을 건너뛰었으면
-- 오류 1091(이미 없음)이 나고 Workbench는 거기서 멈춘다. 그때는
-- 아래 SELECT만 따로 실행해 PRIMARY 하나인지 보면 된다.
DROP INDEX idx_events_type_at ON events;
DROP INDEX idx_events_perf ON events;

-- 남은 인덱스: PRIMARY 하나
SELECT DISTINCT index_name
FROM information_schema.statistics
WHERE table_schema = 'game' AND table_name = 'events';

-- 디스크를 비우고 싶으면 아래 줄 맨 앞의 '-- '를 지우고 실행한다.
-- 다시 필요하면 make_events.sql 로 똑같이 만들 수 있다.
-- DROP TABLE events;
