-- 10장 2절 숫자 줄을 만들어 가는 중간 상태(MySQL)
USE civic;

-- 첫 SELECT만: 시작 줄 하나
-- 예측: 1행 / 실제: 1행 (0)
SELECT 0 AS n;

-- 멈춤 조건을 n < 2로: 0에서 시작해 두 바퀴 돌고 멈춥니다.
-- 예측: 3행 / 실제: 3행
WITH RECURSIVE nums (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 2
)
SELECT n
FROM nums;
