-- 10장 2절 시–구–동을 펼쳐 가는 중간 상태(Oracle)

-- 시작 줄만(LEVEL 1): 시 한 줄
-- 예측: 1행 / 실제: 1행 (1, 푸른시, /푸른시)
SELECT LEVEL AS depth,
       LPAD(' ', 2 * (LEVEL - 1)) || region_name AS name,
       SYS_CONNECT_BY_PATH(region_name, '/') AS path
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
       AND LEVEL <= 1;

-- 한 단계만 내려가기(LEVEL 2까지): 시 1 + 구 4
-- 예측: 5행 / 실제: 5행
SELECT LEVEL AS depth,
       LPAD(' ', 2 * (LEVEL - 1)) || region_name AS name,
       SYS_CONNECT_BY_PATH(region_name, '/') AS path
FROM regions
START WITH parent_id IS NULL
CONNECT BY PRIOR region_id = parent_id
       AND LEVEL <= 2
ORDER SIBLINGS BY region_name;
