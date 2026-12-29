SET NAMES utf8mb4;
-- 따라 풀기 중간: 안쪽에서 15레벨만 꺼내 3위 자리를 봅니다.
-- 번호 셋을 나란히 붙였습니다.
USE game;

-- 예측: 10행 / 실제: 10행
WITH ranked AS (
    SELECT level,
           player_id,
           exp,
           ROW_NUMBER() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS row_no,
           RANK() OVER (PARTITION BY level
                        ORDER BY exp DESC) AS rank_no,
           DENSE_RANK() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS dense_no
    FROM players
)
SELECT player_id,
       exp,
       row_no,
       rank_no,
       dense_no
FROM ranked
WHERE level = 15
ORDER BY row_no;
