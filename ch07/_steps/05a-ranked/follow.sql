SET NAMES utf8mb4;
-- 따라 풀기 출발: 플레이어 한 명이 한 행. 레벨 안에서 경험치 순서로
-- 번호를 붙입니다. 행이 줄지 않는지부터 봅니다(WITH 안쪽이 될 쿼리).
USE game;

-- 예측: 600행 / 실제: 600행
SELECT level,
       player_id,
       exp,
       ROW_NUMBER() OVER (PARTITION BY level
                          ORDER BY exp DESC) AS row_no
FROM players
ORDER BY level, row_no;
