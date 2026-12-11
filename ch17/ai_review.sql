SET NAMES utf8mb4;
-- 17장 AI 개선안 두 번 확인: ① 같은 답인가 ② 정말 덜 읽나
-- ch17.sql을 끝까지 실행한 뒤(인덱스 idx_events_at,
-- idx_events_player_at가 있는 상태) 위에서부터 한 문장씩 실행한다.
-- AI 쿼리와 CREATE INDEX는 ai_*.sql 원문 그대로다(고치지 않음).
-- 여기서 만든 AI 인덱스 둘도 cleanup.sql이 지운다.

USE game;


-- ■ 17-7 처음 질문(쿼리 ①)에 대한 개선안
-- OpenAI 고친 쿼리. 확인 1: 같은 답인가
-- 이름: ai-openai-slow
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';

-- 아직 AI 인덱스가 없을 때: ch17.sql에서 만든 시각 인덱스를 쓴다
-- 계획: events type=range key=idx_events_at
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';

-- OpenAI가 제안한 인덱스(원문 그대로)
CREATE INDEX idx_events_type_at ON events (event_type, event_at);

-- 확인 2: 정말 덜 읽나. 시각 인덱스(16,492행)보다 덜 읽는지 본다
-- 계획: events type=range key=idx_events_type_at
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';

-- 분석: Index range scan on events using idx_events_type_at
-- 분석: rows=2710 loops=1
EXPLAIN ANALYZE
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';

-- 시간: ai-openai-slow
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at <  '2026-12-01 00:00:00';

-- 인덱스만 만들고 쿼리는 DATE()로 그대로 두면
-- 계획: events type=ref key=idx_events_type_at
EXPLAIN
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 'buy' 이벤트를 모두 훑으며 날짜를 하나씩 본다(rows는 걸러진 뒤 값)
-- 분석: Index lookup on events using idx_events_type_at
EXPLAIN ANALYZE
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 시간: date-with-ai-index
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT COUNT(*) AS buy_events, SUM(amount) AS buy_amount
FROM events
WHERE DATE(event_at) = '2026-11-30'
  AND event_type = 'buy';

-- 위 계획이 훑은 'buy' 이벤트가 모두 몇 개인지 직접 센다
-- 실제: 1행 (166700)
SELECT COUNT(*) FROM events WHERE event_type = 'buy';

-- Gemini 고친 쿼리(확인 1)
-- 이름: ai-gemini-slow
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';

-- Gemini가 제안한 인덱스(원문 그대로). OpenAI의 대안 인덱스와 열이 같다
CREATE INDEX idx_events_perf ON events (event_type, event_at, amount);

-- 확인 2: 표를 찾아가지 않고 인덱스만 읽는지(Using index)
-- 계획: events type=range key=idx_events_perf
EXPLAIN
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';

-- 분석: Covering index range scan on events using idx_events_perf
-- 분석: rows=2710 loops=1
EXPLAIN ANALYZE
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';

-- 시간: ai-gemini-slow
-- 같은 결과: q1-before
-- 실제: 1행 (2710, 132784)
SELECT 
    COUNT(*) AS buy_events, 
    SUM(amount) AS buy_amount
FROM events
WHERE event_type = 'buy'
  AND event_at >= '2026-11-30 00:00:00'
  AND event_at < '2026-12-01 00:00:00';


-- ■ 17-8 실행 계획을 보여 준 질문(쿼리 ③)에 대한 개선안
-- AI 인덱스 둘을 만든 뒤라 통계를 다시 새로 고친다(ch17.sql 17-3)
-- 실제: 1행
ANALYZE TABLE events;

-- OpenAI: JOIN LATERAL … ORDER BY … LIMIT 1. 확인 1
-- 이름: ai-openai-explain
-- 같은 결과: q3-before
-- 시간: ai-openai-explain
-- 실제: 13행
SELECT p.player_id, e.event_at, e.event_type
FROM players AS p
JOIN LATERAL (
    SELECT x.event_at
    FROM events AS x
    WHERE x.player_id = p.player_id
    ORDER BY x.event_at DESC
    LIMIT 1
) AS latest ON TRUE
JOIN events AS e
    ON e.player_id = p.player_id
   AND e.event_at = latest.event_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- 계획: p type=index key=PRIMARY / <derived2> type=ALL key=NULL
-- 계획: e type=ref key=idx_events_player_at
-- 계획: x type=ref key=idx_events_player_at
EXPLAIN
SELECT p.player_id, e.event_at, e.event_type
FROM players AS p
JOIN LATERAL (
    SELECT x.event_at
    FROM events AS x
    WHERE x.player_id = p.player_id
    ORDER BY x.event_at DESC
    LIMIT 1
) AS latest ON TRUE
JOIN events AS e
    ON e.player_id = p.player_id
   AND e.event_at = latest.event_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- 확인 2: 플레이어마다 '하나만 읽고 멈추는지'
-- 분석: Sort: x.event_at DESC, limit input to 1 row(s) per chunk
-- 분석: rows=1686 loops=13
EXPLAIN ANALYZE
SELECT p.player_id, e.event_at, e.event_type
FROM players AS p
JOIN LATERAL (
    SELECT x.event_at
    FROM events AS x
    WHERE x.player_id = p.player_id
    ORDER BY x.event_at DESC
    LIMIT 1
) AS latest ON TRUE
JOIN events AS e
    ON e.player_id = p.player_id
   AND e.event_at = latest.event_at
WHERE p.level >= 22
ORDER BY p.player_id;

-- Gemini: RANK() 윈도우 함수. 확인 1
-- 이름: ai-gemini-explain
-- 같은 결과: q3-before
-- 시간: ai-gemini-explain
-- 실제: 13행
WITH ranked_events AS (
    SELECT p.player_id, e.event_at, e.event_type,
           RANK() OVER (PARTITION BY p.player_id ORDER BY e.event_at DESC) AS rnk
    FROM players p
    JOIN events e ON e.player_id = p.player_id
    WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked_events
WHERE rnk = 1
ORDER BY player_id;

-- 확인 2. 계획은 표본으로 낸 추정값에 따라 갈린다(ANALYZE 직후도)
-- idx_events_player_at 쪽이면 13명의 이벤트(21,919행)만 찾아 읽는다
-- 다 읽는 계획(Table scan on e)이 나오면 ANALYZE TABLE 뒤 다시 잰다
-- 분석: Window aggregate: rank() | rows=21919 loops=1
-- 분석: Index lookup on e using idx_events_player_at
-- 다시: ANALYZE TABLE events;
EXPLAIN ANALYZE
WITH ranked_events AS (
    SELECT p.player_id, e.event_at, e.event_type,
           RANK() OVER (PARTITION BY p.player_id ORDER BY e.event_at DESC) AS rnk
    FROM players p
    JOIN events e ON e.player_id = p.player_id
    WHERE p.level >= 22
)
SELECT player_id, event_at, event_type
FROM ranked_events
WHERE rnk = 1
ORDER BY player_id;


-- ■ 17-9 지금 남은 인덱스
-- 실제: 5행
SELECT DISTINCT index_name
FROM information_schema.statistics
WHERE table_schema = 'game' AND table_name = 'events'
ORDER BY index_name;
