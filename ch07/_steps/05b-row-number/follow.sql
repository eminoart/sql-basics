SET NAMES utf8mb4;
-- 따라 풀기 중간: 번호 붙인 결과를 WITH로 감싸 바깥에서 3번까지.
-- 도윤이 처음 짠 쿼리입니다. 레벨 25개라 75행일까요?
USE game;

-- 예측: 75행 / 실제: 67행
WITH ranked AS (
    SELECT level,
           player_id,
           exp,
           ROW_NUMBER() OVER (PARTITION BY level
                              ORDER BY exp DESC) AS row_no
    FROM players
)
SELECT level,
       player_id,
       exp,
       row_no
FROM ranked
WHERE row_no <= 3
ORDER BY level, row_no;
