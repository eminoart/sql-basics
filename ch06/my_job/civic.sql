SET NAMES utf8mb4;
-- 6장 내 직무로 풀기: 공공(푸른시, 풀이 전체)
-- 문제: 같은 구의 동 평균보다 민원이 많은 동
-- 순서: 동별 민원 수 → 구별 평균 → 비교. WITH 단계마다 따로 실행합니다.
USE civic;

-- dong_counts만: 동별 민원 수. 지역을 모르는 민원(NULL)은 빠집니다.
-- 예측: 동 24곳 / 실제: 24행
WITH dong_counts AS (
    SELECT r.region_id,
           r.region_name,
           r.parent_id,
           COUNT(*) AS complaint_count
    FROM complaints c
    INNER JOIN regions r ON r.region_id = c.region_id
    GROUP BY r.region_id, r.region_name, r.parent_id
)
SELECT *
FROM dong_counts
ORDER BY region_id;

-- 검산: 동별 민원 수의 합. 2,400건 중 지역 모르는 269건이 빠집니다.
-- 예측: 2400 - 269 / 실제: 1행 (24, 2131)
WITH dong_counts AS (
    SELECT r.region_id,
           r.region_name,
           r.parent_id,
           COUNT(*) AS complaint_count
    FROM complaints c
    INNER JOIN regions r ON r.region_id = c.region_id
    GROUP BY r.region_id, r.region_name, r.parent_id
)
SELECT COUNT(*) AS dong_count,
       SUM(complaint_count) AS complaint_count
FROM dong_counts;

-- gu_avgs까지: 구별 평균(구마다 동 6곳)
-- 예측: 4행 / 실제: 4행
WITH dong_counts AS (
    SELECT r.region_id,
           r.region_name,
           r.parent_id,
           COUNT(*) AS complaint_count
    FROM complaints c
    INNER JOIN regions r ON r.region_id = c.region_id
    GROUP BY r.region_id, r.region_name, r.parent_id
),
gu_avgs AS (
    SELECT parent_id,
           AVG(complaint_count) AS avg_count
    FROM dong_counts
    GROUP BY parent_id
)
SELECT *
FROM gu_avgs
ORDER BY parent_id;

-- 완성: 구 평균보다 민원이 많은 동. 구 이름은 regions를 다시 잇습니다.
-- 예측: 동의 절반쯤 / 실제: 12행
WITH dong_counts AS (
    SELECT r.region_id,
           r.region_name,
           r.parent_id,
           COUNT(*) AS complaint_count
    FROM complaints c
    INNER JOIN regions r ON r.region_id = c.region_id
    GROUP BY r.region_id, r.region_name, r.parent_id
),
gu_avgs AS (
    SELECT parent_id,
           AVG(complaint_count) AS avg_count
    FROM dong_counts
    GROUP BY parent_id
)
SELECT gu.region_name AS gu_name,
       dc.region_name AS dong_name,
       dc.complaint_count,
       ROUND(ga.avg_count, 1) AS gu_avg
FROM dong_counts dc
INNER JOIN gu_avgs ga ON ga.parent_id = dc.parent_id
INNER JOIN regions gu ON gu.region_id = dc.parent_id
WHERE dc.complaint_count > ga.avg_count
ORDER BY dc.region_id;
