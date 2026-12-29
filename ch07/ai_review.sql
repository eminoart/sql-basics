SET NAMES utf8mb4;
-- AI 검수: "별빛농장 레벨별로 경험치가 높은 플레이어 3명씩 뽑아 줘."
-- 테이블: players(player_id, nickname, joined_at, platform, level,
-- exp)
-- AI 쿼리는 받은 그대로입니다(줄 끝 공백만 지움). 두 모델 모두
-- ROW_NUMBER로 잘랐습니다. 동점이 있는 레벨에서 누가 빠지는지 봅니다.
USE game;

-- OpenAI gpt-6.2-sol 응답(2026-12-10, 원문). 동점이면 player_id가
-- 작은 쪽을 남긴다고 밝혔습니다.
-- 예측: 75행 / 실제: 67행
WITH ranked_players AS (
    SELECT
        player_id,
        nickname,
        level,
        exp,
        ROW_NUMBER() OVER (
            PARTITION BY level
            ORDER BY exp DESC, player_id ASC
        ) AS level_rank
    FROM players
)
SELECT level, level_rank, player_id, nickname, exp
FROM ranked_players
WHERE level_rank <= 3
ORDER BY level, level_rank;

-- Gemini gemini-3.8-flash 응답(2026-12-10, 원문). 동점 기준 없음.
-- 예측: 75행 / 실제: 67행
WITH RankedPlayers AS (
    SELECT
        player_id,
        nickname,
        platform,
        level,
        exp,
        -- 레벨별로 묶고(PARTITION BY), 경험치 내림차순(ORDER BY)으로 순위를 매김
        ROW_NUMBER() OVER (PARTITION BY level ORDER BY exp DESC) AS rnk
    FROM
        players
)
SELECT
    level,
    rnk AS rank_in_level,
    player_id,
    nickname,
    exp,
    platform
FROM
    RankedPlayers
WHERE
    rnk <= 3
ORDER BY
    level ASC,
    rnk ASC;

-- 15레벨만: OpenAI 응답의 안쪽(WITH 부분)을 그대로 두고 바깥만 바꿈.
-- 15750 동점 두 명 가운데 162번이 4번이 되어 빠집니다.
-- 예측: 10행 / 실제: 10행
WITH ranked_players AS (
    SELECT
        player_id,
        nickname,
        level,
        exp,
        ROW_NUMBER() OVER (
            PARTITION BY level
            ORDER BY exp DESC, player_id ASC
        ) AS level_rank
    FROM players
)
SELECT player_id, exp, level_rank
FROM ranked_players
WHERE level = 15
ORDER BY level_rank;

-- Gemini가 "동점자를 모두 포함"하려면 쓰라고 한 DENSE_RANK로 함수
-- 이름만 바꾸면? 3위와 동점이 아닌 사람까지 들어옵니다.
-- 예측: 71행 / 실제: 80행
WITH ranked AS (
    SELECT level,
           player_id,
           exp,
           DENSE_RANK() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS dense_no
    FROM players
)
SELECT level,
       player_id,
       exp,
       dense_no
FROM ranked
WHERE dense_no <= 3
ORDER BY level, dense_no, player_id;

-- 3위 동점을 함께 남기는 것은 RANK입니다(ch07.sql 완성과 같음).
-- 예측: 71행 / 실제: 71행
WITH ranked AS (
    SELECT level,
           player_id,
           exp,
           RANK() OVER (PARTITION BY level
                        ORDER BY exp DESC) AS rank_no
    FROM players
)
SELECT level,
       player_id,
       exp,
       rank_no
FROM ranked
WHERE rank_no <= 3
ORDER BY level, rank_no, player_id;

-- 레벨마다 세 함수로 자른 인원이 다른 곳만
-- 예측: 몇 레벨 / 실제: 9행
WITH ranked AS (
    SELECT level,
           ROW_NUMBER() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS row_no,
           RANK() OVER (PARTITION BY level
                        ORDER BY exp DESC) AS rank_no,
           DENSE_RANK() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS dense_no
    FROM players
),
level_counts AS (
    SELECT level,
           SUM(CASE WHEN row_no <= 3 THEN 1 ELSE 0 END)
             AS by_row_number,
           SUM(CASE WHEN rank_no <= 3 THEN 1 ELSE 0 END) AS by_rank,
           SUM(CASE WHEN dense_no <= 3 THEN 1 ELSE 0 END)
             AS by_dense_rank
    FROM ranked
    GROUP BY level
)
SELECT level,
       by_row_number,
       by_rank,
       by_dense_rank
FROM level_counts
WHERE by_row_number <> by_dense_rank
ORDER BY level;
