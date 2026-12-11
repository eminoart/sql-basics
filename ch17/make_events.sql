SET NAMES utf8mb4;
-- 17장 튜닝용 대용량 이벤트 표 만들기
-- 별빛농장(game) DB에 events 표를 만들고 행을 채운다.
-- 0장의 load_all.sql 을 먼저 실행해 game DB가 있어야 한다.
--
-- 행 수는 아래 @rows 한 곳만 바꾼다.
--   1000000 : 책의 기본값(100만 행)
--    100000 : 노트북이 느리거나 디스크가 빠듯할 때(작은 규모)
-- 같은 @rows 면 누가 실행해도 같은 데이터가 나온다
-- (난수 대신 번호로 만든 MD5 값을 쓰기 때문. 암호 용도가 아니라
--  고르게 흩어진 수를 얻으려고 쓴다).
-- 인덱스는 만들지 않는다. 17장 본문에서 하나씩 만든다.

SET @rows = 1000000;

USE game;
DROP TABLE IF EXISTS events;
CREATE TABLE events (
  event_id    INT          NOT NULL,
  player_id   INT          NOT NULL,
  event_at    DATETIME     NOT NULL,
  event_type  VARCHAR(10)  NOT NULL,
  item_id     INT          NULL,  -- 아이템과 관계없는 이벤트는 NULL
  amount      INT          NOT NULL,
  PRIMARY KEY (event_id)
);

-- 0~9 숫자 줄을 여러 번 곱해 1부터 @rows까지 번호를 만든다.
-- h1·h2·h3은 번호마다 정해지는 0~4294967295 사이의 수.
INSERT INTO events
WITH digits AS (
  SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2
  UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
  UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
  UNION ALL SELECT 9
),
seq AS (
  SELECT 1 + a.d + 10 * b.d + 100 * c.d + 1000 * e.d
         + 10000 * f.d + 100000 * g.d + 1000000 * h.d AS n
  FROM digits a, digits b, digits c, digits e, digits f,
       digits g, digits h
),
hashed AS (
  SELECT n, MD5(n) AS m
  FROM seq
  WHERE n <= @rows
),
parts AS (
  SELECT n,
         CONV(SUBSTRING(m, 1, 8), 16, 10) AS h1,
         CONV(SUBSTRING(m, 9, 8), 16, 10) AS h2,
         CONV(SUBSTRING(m, 17, 8), 16, 10) AS h3
  FROM hashed
)
SELECT n,
       1 + h1 % 600,
       '2026-10-01' + INTERVAL h2 % 5270400 SECOND,
       ELT(1 + h3 % 6,
           'login', 'plant', 'harvest', 'quest', 'buy', 'logout'),
       CASE WHEN h3 % 6 IN (1, 2, 4)
            THEN 1 + (h3 DIV 6) % 30 END,
       (h1 DIV 600) % 100
FROM parts
ORDER BY n;  -- 번호 순서로 넣어야 표가 덜 흩어진다

SELECT COUNT(*) AS event_rows FROM events;

-- 표 크기(MB). ANALYZE TABLE로 통계를 새로 고친 뒤에 본다
ANALYZE TABLE events;
SELECT ROUND(data_length / 1024 / 1024, 1) AS data_mb
FROM information_schema.tables
WHERE table_schema = 'game' AND table_name = 'events';
