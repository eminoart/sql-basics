SET NAMES utf8mb4;
-- 17장 느린 쿼리 튜닝: 실행 계획을 읽고 인덱스로 고치기
-- make_events.sql 로 game.events(100만 행)를 만든 뒤 위에서부터
-- 한 문장씩 실행한다. 인덱스를 만들고 지우는 문장이 있어 순서를
-- 바꾸면 실행 계획이 달라진다.
-- EXPLAIN의 rows는 추정값이라 실행할 때마다 조금씩 다를 수 있다.
-- EXPLAIN ANALYZE는 쿼리를 실제로 실행한다(시간이 걸린다).
-- 장을 마치면 cleanup.sql 로 이 장에서 만든 인덱스를 지운다.

USE game;

-- ■ 17-1 표 크기 확인
-- 실제: 1행 (1000000)
SELECT COUNT(*) AS event_rows FROM events;

-- 실제: 1행 (PRIMARY)
SELECT GROUP_CONCAT(DISTINCT index_name) AS indexes
FROM information_schema.statistics
WHERE table_schema = 'game' AND table_name = 'events';


-- ■ 17-2 느린 쿼리 ①: 11월 30일 구매 이벤트 수와 금액
-- 이름: q1-before
-- 시간: q1-before
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 계획: events type=ALL key=NULL
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 분석: Table scan on events | rows=1e+6 loops=1
EXPLAIN ANALYZE
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 이벤트 시각 열에 인덱스를 만든다
CREATE INDEX idx_events_at ON events (event_at);

-- 인덱스가 있어도 열을 DATE()로 감싸면 쓰지 못한다
-- 계획: events type=ALL key=NULL
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 고쳐 쓰기: 열은 그대로 두고 범위로(3장 '이상~미만')
-- 이름: q1-after
-- 같은 결과: q1-before
-- 시간: q1-after
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_at >= '2026-11-30'
  AND event_at <  '2026-12-01'
  AND event_type = 'buy';

-- 계획: events type=range key=idx_events_at
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_at >= '2026-11-30'
  AND event_at <  '2026-12-01'
  AND event_type = 'buy';

-- 분석: Index range scan on events using idx_events_at
EXPLAIN ANALYZE
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_at >= '2026-11-30'
  AND event_at <  '2026-12-01'
  AND event_type = 'buy';


-- ■ 17-3 느린 쿼리 ②: 449번 플레이어의 11월 이벤트 종류별 집계
-- 이름: q2-before
-- 시간: q2-before
-- 실제: 6행
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 계획: events type=ALL key=NULL
EXPLAIN
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 분석: Table scan on events | rows=1e+6 loops=1
EXPLAIN ANALYZE
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 복합 인덱스 (시각, 플레이어): 범위 조건 열이 앞
CREATE INDEX idx_events_at_player ON events (event_at, player_id);

-- 계획: events type=ALL key=NULL
EXPLAIN
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 쓰이지 않는 인덱스는 지운다
DROP INDEX idx_events_at_player ON events;

-- 복합 인덱스 (플레이어, 시각): 같다(=) 조건 열이 앞
CREATE INDEX idx_events_player_at ON events (player_id, event_at);

-- 인덱스를 만든 뒤 표 통계를 새로 고친다. 옵티마이저는 이 통계
-- (값이 몇 가지인지 같은 추정)로 계획을 고른다. 통계가 낡거나
-- 표본이 치우치면 같은 쿼리도 계획이 달라질 수 있다(17-5 RANK)
-- 실제: 1행
ANALYZE TABLE events;

-- 계획: events type=range key=idx_events_player_at
EXPLAIN
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 분석: Index range scan on events using idx_events_player_at
EXPLAIN ANALYZE
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;

-- 이름: q2-after
-- 같은 결과: q2-before
-- 시간: q2-after
-- 실제: 6행
SELECT event_type, COUNT(*) AS events, SUM(amount) AS amount
FROM events
WHERE player_id = 449
  AND event_at >= '2026-11-01'
  AND event_at <  '2026-12-01'
GROUP BY event_type
ORDER BY event_type;


-- ■ 17-4 인덱스를 못 타는 세 가지(짧은 예)
-- 하나: 열을 함수로 감싼다 → 17-2의 DATE(event_at)
-- 둘: 앞에 %가 붙은 LIKE. 보기용 인덱스를 잠깐 만든다
CREATE INDEX idx_events_type ON events (event_type);

-- 계획: events type=range key=idx_events_type
EXPLAIN
SELECT COUNT(*) AS harvest_events
FROM events
WHERE event_type LIKE 'har%';

-- 계획: events type=index key=idx_events_type
EXPLAIN
SELECT COUNT(*) AS harvest_events
FROM events
WHERE event_type LIKE '%vest';

-- 분석: Covering index range scan on events using idx_events_type
EXPLAIN ANALYZE
SELECT COUNT(*) AS harvest_events
FROM events
WHERE event_type LIKE 'har%';

-- 분석: Covering index scan on events using idx_events_type
EXPLAIN ANALYZE
SELECT COUNT(*) AS harvest_events
FROM events
WHERE event_type LIKE '%vest';
-- '%vest'가 index인 것은 COUNT(*)라 인덱스만 훑어서다(SELECT *면 ALL)
DROP INDEX idx_events_type ON events;

-- 셋: 형 변환. 날짜·시각 열을 글자처럼 LIKE로 비교한다
-- 이름: q1-like
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_at LIKE '2026-11-30%'
  AND event_type = 'buy';

-- 계획: events type=ALL key=NULL
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_at LIKE '2026-11-30%'
  AND event_type = 'buy';


-- ■ 17-5 느린 쿼리 ③: 레벨 22 이상 플레이어의 마지막 이벤트
-- 상관 서브쿼리(6장). 100만 행에서는 몇 초 걸린다
-- 이름: q3-before
-- 시간: q3-before
-- 실제: 13행
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN events e ON e.player_id = p.player_id
WHERE p.level >= 22
  AND e.event_at = (SELECT MAX(x.event_at)
                    FROM events x
                    WHERE x.player_id = e.player_id)
ORDER BY p.player_id;

-- 계획: p type=index key=PRIMARY
-- 계획: e type=ref key=idx_events_player_at
-- 계획: x type=ref key=idx_events_player_at
EXPLAIN
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN events e ON e.player_id = p.player_id
WHERE p.level >= 22
  AND e.event_at = (SELECT MAX(x.event_at)
                    FROM events x
                    WHERE x.player_id = e.player_id)
ORDER BY p.player_id;

-- 분석: loops=21919
EXPLAIN ANALYZE
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN events e ON e.player_id = p.player_id
WHERE p.level >= 22
  AND e.event_at = (SELECT MAX(x.event_at)
                    FROM events x
                    WHERE x.player_id = e.player_id)
ORDER BY p.player_id;

-- 고쳐 쓰기: 플레이어별 마지막 시각을 한 번에 구해(인라인 뷰)
-- 그 시각의 이벤트를 붙인다
-- 이름: q3-after
-- 같은 결과: q3-before
-- 시간: q3-after
-- 실제: 13행
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN (SELECT player_id, MAX(event_at) AS last_at
      FROM events
      GROUP BY player_id) AS l
  ON l.player_id = p.player_id
JOIN events e
  ON e.player_id = l.player_id
 AND e.event_at = l.last_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- 계획: <derived2> type=ALL key=NULL / p type=eq_ref key=PRIMARY
-- 계획: e type=ref key=idx_events_player_at
-- 계획: events type=range key=idx_events_player_at
EXPLAIN
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN (SELECT player_id, MAX(event_at) AS last_at
      FROM events
      GROUP BY player_id) AS l
  ON l.player_id = p.player_id
JOIN events e
  ON e.player_id = l.player_id
 AND e.event_at = l.last_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- 분석: Covering index skip scan for grouping
EXPLAIN ANALYZE
SELECT p.player_id, e.event_at, e.event_type
FROM players p
JOIN (SELECT player_id, MAX(event_at) AS last_at
      FROM events
      GROUP BY player_id) AS l
  ON l.player_id = p.player_id
JOIN events e
  ON e.player_id = l.player_id
 AND e.event_at = l.last_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- 다른 길: 윈도우 함수(7장). 마지막 시각이 같은 이벤트가 둘이면
-- 둘 다 남도록 RANK. 답은 같지만 읽는 양을 따로 본다
-- 이름: q3-window
-- 같은 결과: q3-before
-- 시간: q3-window
-- 실제: 13행
WITH ranked AS (
  SELECT e.player_id, e.event_at, e.event_type,
         RANK() OVER (PARTITION BY e.player_id
                      ORDER BY e.event_at DESC) AS rnk
  FROM players p
  JOIN events e ON e.player_id = p.player_id
  WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked
WHERE rnk = 1
ORDER BY player_id;

-- 통계에 따라 계획이 갈린다: 13명의 이벤트만 찾아 읽거나(아래),
-- events 100만 행을 다 읽는다(Table scan on e). 다 읽는 쪽이 나오면
-- ANALYZE TABLE events; 를 다시 실행하고 다시 재 본다
-- 분석: Window aggregate
-- 분석: Index lookup on e using idx_events_player_at
-- 다시: ANALYZE TABLE events;
EXPLAIN ANALYZE
WITH ranked AS (
  SELECT e.player_id, e.event_at, e.event_type,
         RANK() OVER (PARTITION BY e.player_id
                      ORDER BY e.event_at DESC) AS rnk
  FROM players p
  JOIN events e ON e.player_id = p.player_id
  WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked
WHERE rnk = 1
ORDER BY player_id;


-- ■ 17-6 지금 남은 인덱스
-- 실제: 1행 (idx_events_at,idx_events_player_at,PRIMARY)
SELECT GROUP_CONCAT(DISTINCT index_name ORDER BY index_name)
       AS indexes
FROM information_schema.statistics
WHERE table_schema = 'game' AND table_name = 'events';
